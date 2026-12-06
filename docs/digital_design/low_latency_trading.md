# Low-Latency Trading Systems

## Essentials

- **HFT**: high speed: trade before anyone else can → optimize everything; tiny profits; high volume → cumulatively massive profits
    - Profit sources: price differences between exchanges (arbitrage), temporary imbalances in the order book, slow price updates (latency arbitrage)
    - Profit ≈ spread (ask − bid) × number of trades (the market-making edge)
- **Data flow**: market data (multicast UDP) → feed handler → order book → event pipeline → trading strategy → smart order router + risk → exchange → OMS
- **Where FPGAs fit**: the simple, latency-critical tick-to-trade path; sometimes all on FPGA, sometimes the FPGA fires on triggers loaded by software
- **FPGA team flavors**: algorithm/DSP (predictions) vs Ethernet/networking controller (move data host ↔ wire)

## Depth

### Architecture

The architecture from [Inside a Real High-Frequency Trading System](https://www.youtube.com/watch?v=iwRaNYa8yTw):

``` mermaid
flowchart LR
    %% --- External actors ---
    LMD([Latency Monitoring<br/>Dashboards])
    OMSext([Order Management<br/>System])

    subgraph COLO["CO-LOCATION (NYSE)"]
      direction LR

      subgraph NET["NETWORK INFRASTRUCTURE"]
        MD[Multicast Distributor]
        NIC[Ultra-Low-Latency NIC]
        TCP[Custom TCP Stack]
      end

      subgraph MDI["MARKET DATA INGESTION"]
        FH[Market Data Feed Handler]
      end

      subgraph IMOB["IN-MEMORY ORDER BOOK"]
        OBA[(Order Book Replica A)]
        OBB[(Order Book Replica B)]
      end

      subgraph EDP["EVENT-DRIVEN PIPELINE"]
        LFQ[Lock-Free Queue]
        NSC[Nanosecond Clock]
      end

      subgraph FPGA["TRADING STRATEGY — HARDWARE (FPGA)"]
        FE["FPGA Engine<br/>(simple, latency-critical)"]
      end

      SOR[SmartOrderRouter]

      subgraph RC["RISK & COMPLIANCE"]
        PTC[Pre-Trade Compliance]
        RE[RiskEngine]
      end

      subgraph EX["EXCHANGES"]
        NASDAQ((NASDAQ))
        NYSE((NYSE))
      end

      subgraph MMSE["TRADING STRATEGY — SOFTWARE"]
        MME["Market-Making Engine<br/>(complex: stat / ML)"]
      end

      subgraph MON["MONITORING & METRICS"]
        MC[Metrics Collector]
        LD[Latency Dashboard]
      end

      subgraph ORCH["ORCHESTRATION (PYTHON/GO)"]
        ORC[Python/Go Orchestrator]
      end

      subgraph OMS["ORDER MANAGEMENT SYSTEM (OMS)"]
        OMSsvc[(OMS Service)]
      end
    end

    %% --- Market data path ---
    MD -->|multicast feed| FH
    NIC -->|kernel bypass| FH
    TCP -.->|custom TCP| FH
    FH --> OBA
    OBA -->|in-memory replication| OBB

    %% --- Event-driven pipeline ---
    OBA -->|publish events| LFQ
    LFQ -->|timestamp events| NSC
    NSC -->|event stream| FE
    LFQ -->|time sync| FE

    %% --- Tick-to-trade path ---
    FE -->|tick-to-trade| SOR
    SOR --> PTC
    PTC --> RE
    RE -.-> SOR
    SOR --> NASDAQ
    SOR --> NYSE

    %% --- Market-making path ---
    LFQ -->|market events| MME
    MME -->|update quotes| OBA
    MME -->|order entry| OMSsvc
    SOR -->|route / execution log| OMSsvc

    %% --- Monitoring ---
    FE -.->|metrics| MC
    SOR -.->|metrics| MC
    RE -.->|metrics| MC
    MC --> LD
    LD -.-> LMD

    %% --- OMS + orchestration ---
    OMSsvc -.-> OMSext
    ORC -.->|deploy / configure| FH
    ORC -.->|deploy / configure| SOR
    ORC -.->|deploy / configure| MME

    %% --- Styling ---
    style NET stroke:#c026d3,stroke-width:1px
    style MDI stroke:#a855f7,stroke-width:1px
    style IMOB stroke:#ef4444,stroke-width:1px
    style EDP stroke:#94a3b8,stroke-width:1px
    style FPGA stroke:#14b8a6,stroke-width:1px
    style RC stroke:#eab308,stroke-width:1px
    style EX stroke:#22c55e,stroke-width:1px
    style MMSE stroke:#14b8a6,stroke-width:1px
    style MON stroke:#f59e0b,stroke-width:1px
    style ORCH stroke:#3b82f6,stroke-width:1px
    style OMS stroke:#3b82f6,stroke-width:1px
```

### Market Data Ingestion

- Get information from stock exchanges
- Multicast feeds over UDP ([Networking Datapaths](networking.md)): the exchange broadcasts one stream to all subscribers at once
    - Fair (no per-client send order) + scales to millions of msgs/sec (vs a separate copy per client)
    - Subscribe to what you're interested in
    - Tradeoff: unreliable; detect gaps with sequence numbers, recover from redundant A/B (parallel) feeds or a separate (TCP) recovery channel / replay server
- Ultra-low-latency NIC + kernel bypass to get packets off the wire into the app with minimal latency + jitter
    - Normally the OS kernel processes packets (interrupts, copies, context switches) → adds microseconds
    - Kernel bypass (DPDK / Solarflare Onload): the NIC writes straight to user-space memory, the app busy-polls
    - Custom TCP stack: user-space TCP for order entry / outbound (also bypasses the kernel)
- Co-location: in the exchange's facility, physically near the exchange, to reduce travel time
- Market data feed handler: parses the raw stream and decodes the protocol

### Order Book

- Order book: live snapshot of all current buy and sell orders
    - Local reconstruction of the exchange's book, rebuilt tick-by-tick from the market data feed
    - Tracks market state: everyone's resting (live, unfilled) orders
    - Usually only keep the top-N price levels (depth cap) to save memory/latency
    - Spread = best ask − best bid (tops of book)
- Per-venue books + consolidated view (both, layered)
    - One book per venue (each exchange has its own feed + matching engine) → needed for routing + reconstruction
    - Consolidated view derived on top: NBBO (best bid/ask across venues), total depth, cross-venue fair value
        - Lightweight derived structure, not a full copy of orders (holds tops / level sizes, refs into per-venue books)
        - NBBO incrementally maintained (update the cross-venue best when a venue's top changes)
    - Strategies consume the per-venue event stream; read the consolidated view when they need the whole market
        - Cross-venue arbitrage → per-venue detail
        - Whole-market signal → consolidated
        - Market making → own venue + NBBO
- In memory for least latency; replication to ensure fault tolerance
- Eviction: event-driven by the feed
    - Cancel → remove order; fill/trade → reduce size, remove the price level when size = 0
    - Modify / replace → update (may move price level)
    - Sequence gap → invalidate + rebuild from the next snapshot; day orders expire at session end
- Publishes an event on every update (push / publish-on-change)
    - Strategies subscribe to the stream: no request/response on the hot path
    - Event carries the delta, or notifies + the strategy reads the shared in-memory book directly
- Feed's detail level
    - Order by order (L3): fields = order ID, side, price, size, timestamp; for rebuilding the book + managing own orders
    - Aggregated by price level (L2): total size per price; enough to route (SOR picks the venue with the best price)
- Matching: trade a price level at a venue (not a specific order); matched by price-time priority

### Event Pipeline and Timestamps

- Event-driven: each market update triggers immediate processing (no polling / batching); decouples producers from consumers
- Lock-free queue: pass events producer → consumer(s) without locks
    - Locks cause contention / blocking / context switches → jitter; use atomic ops (CAS) instead
        - CAS (compare-and-swap): atomic "if value == expected, set to new"; fail → retry loop, never blocks
    - → higher throughput + lower, more deterministic latency
    - Usually an SPSC ring buffer, such as the LMAX Disruptor
        - SPSC (single-producer single-consumer): one writer + one reader → no contention, just need atomic indices
            - MPSC/MPMC add CAS
        - Ring buffer (bounded circular array): fixed preallocated array, indices wrap at the end
            - No hot-path allocation, cache-friendly
        - LMAX Disruptor: famous optimized ring buffer (built by an exchange)
            - Reusable slots + sequence barriers → millions of msgs/s at sub-µs
    - Busy-poll / spin instead of sleep → pick up the next event in ns (burns a core)
    - Mechanical sympathy: cache-line aligned (avoid false sharing), contiguous for cache locality
    - Hot path: CPU pinning + core isolation (no scheduler jitter), preallocated slots / zero-copy (no malloc/GC)
    - Bounded → needs a backpressure policy when full (overwrite oldest / drop)
- Stamp with a nanosecond-precision clock
    - Maintain sequence ordering (sequence numbers, detect gaps) → deterministic replay
    - Benchmark internal component latencies (timestamp each hop → find bottlenecks)
    - Sync with FPGA engines and exchanges via PTP
- PTP (Precision Time Protocol, IEEE 1588)
    - Syncs clocks across the network to sub-µs / ns (vs NTP's ~ms)
    - Grandmaster clock (GPS-disciplined → UTC) distributes time; slaves (NICs) sync via timestamped messages
    - Measures clock offset + network path delay and corrects both (assumes symmetric delay)
    - Hardware support is key
        - NIC PTP hardware clock (PHC) + hardware timestamping → stamp at the wire, no SW/OS jitter
        - PTP-aware switches (boundary / transparent clocks) correct for in-switch queuing time
- Fans out events in parallel to the trading strategies / decision logic

### Trading Strategies

- Strategy = the decision logic (what/when to trade from market data)
- Inputs: consider many orders, not just the best bid/ask
    - Depth (sizes across price levels) + order book imbalance (bid vs ask size)
    - Multiple instruments / venues (cross-exchange or correlated-asset arbitrage)
    - Manage many of their own resting quotes at once (across levels / instruments)
- Stateful: keep their own memory (separate from the order book + OMS)
    - Inventory / position (for inventory-risk management)
    - Own open orders (to amend / cancel)
    - Rolling stats / signals (volatility, moving averages, ML features)
    - FPGA strategies are leaner on state (expensive in silicon); software holds richer state
- Hardware (FPGA)
    - Decision logic burned into silicon → lowest latency (nanoseconds)
    - Best for simple, latency-critical strategies (e.g. arbitrage, basic market making, inline risk)
        - Arbitrage (pay the spread): buy on one exchange at a lower price and sell on another for a higher price
        - Market making (earn the spread): place resting bid and ask
    - Tradeoff: fastest, but limited complexity and slow to change (re-flash hardware)
- Software (strategy engine, e.g. market making)
    - Based on the event stream, evaluates the current state of the order book, and makes rapid decisions
    - Best for complex strategies that won't fit in hardware
    - Decision examples
        - Quote tighter: narrow the bid-ask spread to win more fills / stay competitive (e.g. 10.00/10.01 vs 9.99/10.02)
        - Widen spread: pull quotes apart to earn more edge / cut risk when uncertain (e.g. 9.98/10.04)
        - Pull orders: cancel resting quotes entirely to avoid getting picked off (e.g. just before news)
    - Decisions based on
        - Market movements: price trend / direction; skew quotes with the move (e.g. lift quotes if the market is rising)
        - Volatility: how fast prices are moving; widen spreads when it spikes
        - Inventory risk: how far the position is from flat; skew quotes to offload excess (too long → quote to sell)
    - Engine types
        - Rule based: fixed if-then logic (e.g. "if spread > X, quote"); fast + deterministic
        - Statistical: models from historical data (mean reversion, correlations) to estimate fair value
        - Machine learning: learned models predicting short-term moves from many features
    - Tradeoff: flexible / sophisticated, but higher latency (microseconds)
    - Focused on speed and predictability
- Choosing between HW and SW
    - Simple + ultra-low-latency → hardware
    - Complex (statistical, ML, inventory management) → software
    - Hybrid: simple strategies on FPGA, complex ones in software, running in parallel
        - Avoid conflict by design: partition strategies (by instrument, venue, or signal type)
        - When they could conflict, the smart order router + pre-trade risk engine arbitrates
            - Dedup via shared position / inventory state (reject the 2nd order if it breaches limits)
            - FPGA fast path usually wins by latency (acts before software can)
            - Risk gate is the final veto (suppress / cancel conflicting orders)

### Smart Order Router and Risk

- Smart order router: where + how to route orders for optimal execution
    - Which exchange: pick the venue(s) with the best price + available size
    - Market or limit order: market = fill now at any price; limit = only at the limit price or better
- Evaluates based on
    - Liquidity: how much size is available to fill without moving the price
    - Latency: how fast you can reach the venue (the quote may vanish before you arrive)
    - Fill probability: chance the order actually executes (queue position, hidden liquidity)
    - Rebate structures: maker/taker fees: venues pay to post (limit) / charge to take (market) → optimize net cost
- Mechanics
    - Sweep/spray: split a large order and fire IOC child orders to several venues at once
        - Need it when no single venue has enough size at the target price
        - IOC (immediate-or-cancel): each piece fills what it can now, cancels the rest (never rests)
        - Simultaneous (not sequential), so quotes don't fade / others don't race ahead while you hop venues
        - E.g. buy 1,000 @ ≤ 10.02: NASDAQ 400 + NYSE 300 + BATS 300 fired together grabs all before they vanish
    - Sequential: try one venue, route the remainder to the next
    - Post: if not marketable, choose which venue to rest on (for queue priority / rebate)
- Latency "lottery": many connections/routes per exchange; hedge latency + redundancy
- Risk engine ensures
    - Not overspending
    - Order isn't too big
    - Strategy isn't misfiring due to a bug

### OMS and Monitoring

- Order management system = authoritative record of the firm's own orders (vs order book = market state); off the hot path
    - Order sent
    - Status updates: filled, partially filled, rejected
    - Execution timestamps
    - Routes taken
- Coordinates between exchanges, strategy engines, and reporting systems
- Monitoring and metrics stack captures
    - Latency data (dashboard, tick to trade)
    - System health: error rates
    - Performance metrics: throughput, queue depths
        - Queue depth = backlog in internal queues (e.g. the lock-free queue) → early warning that a consumer can't keep up
        - Rising depth → higher queuing latency (Little's Law) → acting on stale data / risk of drops or overflow
- Alerts if any component behaves abnormally
- Necessary for post-trade analysis, compliance reporting, and continuous optimization

### Tick to Trade and Tick to Config

- Tick to trade
    - Latency: market tick in → order out (the core hot-path HFT metric)
    - Reactive: decision logic sits in the FPGA → tick triggers evaluate → fire order
- Tick to config
    - Latency: market tick in → FPGA re-armed (SW updates the HW for the next tick)
    - Predictive: SW (complex algorithms, off the hot path) precomputes responses + pushes them as config
        - Preloads conditional / pre-formed orders into the FPGA ("if price hits X → fire this")
        - Next matching tick → FPGA fires the armed order at HW speed, no SW on the hot path
    - If too slow, ticks won't be able to use it
    - Splits the work: SW thinks ahead of time, FPGA just fires → speed of HW + brains of SW
    - Can also accelerate the traditional SW strategy, to shorten tick to config

### FPGA Trading Datapath

- FPGA applications
    - Data accelerators: parallelized data processing, ML/AI, maths coprocessor (discrete Fourier transform, fixed/floating-point math) → high throughput
    - Execution: listen to market data, perform HW-suitable algorithms, send orders to the exchange, perform risk checks → low latency
- Software-based trading: data goes through the NIC and PCIe into CPU memory
    - PCIe adds latency
    - Software applications have to get access to a CPU core
    - Memory accesses that drop out of cache add latency
- FPGA-accelerated trading: replace the NIC with an FPGA
    - Place all the logic needed to make a trading decision as close as possible to the network
    - FPGA is faster: it starts on a packet as it arrives ([Networking Datapaths](networking.md)), with no PCIe, SW, or scheduling issues
- Path: market data → MAC → market data handling → trading logic → order formatting → TCP stack → output MAC → order entry
    - MAC: unpacks the Ethernet protocols, physical layer → network stream
    - Market data handling: filters out unneeded data, like Ethernet/IPv4/UDP headers and unwanted stocks
        - Payload structure is firm dependent, but typically the first bytes of the payload tell the structure of the rest of the packet
        - In 4-byte increments: instrument (stock) ID, bid price (single-precision float), number of shares
    - Parsed data goes to both the decision logic and future-prediction algorithms
    - Trading logic: basic algorithms in the FPGA → order
    - Order formatting: dependent on the exchange
        - Binary to ASCII
        - Limit checking, to not send too many orders per second
        - Or that the prices sent to the exchange fall within some bound
    - TCP stack: orders go out over TCP, for reliability
        - Requires lots of state tracking, like sequence numbers
        - Need to resend if not acknowledged: state management, buffering
    - Output MAC: re-encodes the information at the lowest level, to be transmitted to the exchange
    - PCIe: status and control; a SW application checks the FPGA logic, controls the filters, or turns them on/off
- The loop is the critical/hot path: make it as fast as possible
- FPGA acts on information from the previous packet; can't do anything with the first packet
- Technical goals: minimize pipelining, close timing harder to save a clock cycle, hand-design everything on the hot path
- Floating point relies on libraries; not as efficient
- Fixed point may have rounding errors
- Requirements
    - No useless logic: every clock cycle matters
    - Memory intensive (decision logic with parameters) → high memory utilization, hard timing closure, difficult place and route
    - Close to the FPGA's Fmax, bound to multiples of the Ethernet clocks (322/644 MHz); 1.2 GHz is out of reach of the FPGA
        - Faster means less logic per clock, uses more LUTs
    - Each Ethernet port has its own clock domain (could be multiple ports per exchange)

### FPGA Development and Testing

- FPGA as a service: continuous development (not product-release development)
    - Custom code-generation tools
    - Mass parallel builds and testing for quick feedback, kicked off on every pull request
    - Test multiple implementation strategies for every modification, to see which one meets timing
- Testing and compliance
    - Mistakes can be considered market manipulation
    - Layered test approach: unit simulation, lab testing, the exchanges' simulated venues
- FPGAs are flexible/adaptable to requirement changes, with a cheaper lifecycle and competitive latency

### FPGA Building Blocks

[FPGA Architecture, Tools and Power](fpga_tools_power.md) covers LUTs, CLBs, routing, and the design flow (Vivado, Quartus).

- CLB: LUT, flop, and mux, combined to build complex hardware units; the mux picks the combinational or registered logic
- LUT: hard-coded if-else table that maps inputs to outputs, usually 4–6 inputs
- I/O blocks connect the FPGA to the outside world
    - Sit next to the I/O pins
    - Can receive or send data, or stay idle
    - Buffer per pin → drive out, read in, or both
        - Output buffer (driver): internal logic → pin; tri-state with output enable (OE)
            - OE = 1 → drives 0/1 onto the pin; OE = 0 → high-Z (disconnected / floating)
            - High-Z = 3rd state → lets the pin flip to input, or many drivers share one wire (bus)
        - Input buffer (receiver): pin → fabric; conditions the signal (threshold, I/O standard LVCMOS / LVDS)
        - Bidirectional pin = input buffer + tri-state output buffer on the same pin; OE picks the direction
        - Registered I/O: optional flops at the pin (IOB / DDR) → better setup/hold, DDR rates
- Comparison
    - CPU: maximum flexibility, at the cost of speed/predictability
    - GPU: complex ASIC for graphics/ML
    - FPGA: faster, but still reprogrammable
    - ASIC: most efficient and fastest, at the cost of only one function; expensive, time-consuming to make

### Software

- C++ in finance
    - Control of GC: don't collect on the hot path (execution path)
    - Memory layout: full control over cache lines, NUMA cores (data path)
    - Predictable codegen: no JIT recompilation changing the hot path at runtime
    - New C++ features transform manual behavior into language features
        - Abstraction: describe what, not how
    - Concurrency is still hard: structured concurrency in C++26

## Standard questions

- Trace a market data update to an order, and where the time goes
- Justify the transport used for market data, and recover from lost packets
- Build and maintain an order book from a feed
- Explain what kernel bypass, co-location, and precise clock sync each save
- Decide what belongs in an FPGA versus software in a trading system
- Contrast reactive (tick-to-trade) and predictive (tick-to-config) FPGA designs
- Pass events between threads without locks
- Choose between busy-polling and blocking for a latency-critical thread
- Describe smart order routing and pre-trade risk checks

## References

- ByteMonk, [*Inside a Real High-Frequency Trading System | HFT Architecture*](https://www.youtube.com/watch?v=iwRaNYa8yTw), YouTube, 2025
- ByteMonk, [*FPGA in HFT Systems Explained | Why Reconfigurable Hardware Beats CPUs*](https://www.youtube.com/watch?v=JmVOEkskft4), YouTube, 2025
- Williston Hayes, [*FPGAs and low latency trading*](https://www.youtube.com/watch?v=RCb8PsdipHI), FPL 2020
- Bras Patta, [*FPGA Usage in Trading Systems*](https://www.youtube.com/watch?v=yJiIfbAx_O8), FPGA Horizons, 2025
- Juan Alday, [*Why C++ Wins in Finance*](https://www.youtube.com/watch?v=InLxLEqg_fs), YouTube, 2026
- IEEE, [*IEEE Standard for a Precision Clock Synchronization Protocol for Networked Measurement and Control Systems*](https://standards.ieee.org/ieee/1588/6825/), IEEE 1588-2019
- Martin Thompson, Dave Farley, Michael Barker, Patricia Gee, and Andrew Stewart, [*LMAX Disruptor: High performance alternative to bounded queues for exchanging data between concurrent threads*](https://lmax-exchange.github.io/disruptor/disruptor.html), 2011
