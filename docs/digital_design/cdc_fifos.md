# Clock Domain Crossing and FIFOs

## Essentials

- **When is a CDC needed?**
- How to synchronize
- **FIFO depth calculation** from rates + burst length
- **Async FIFO**: gray-coded read/write pointers, pointer synchronizers, full/empty generation; draw the block diagram
- **MTBF**: more sync stages = safer

## Depth

- **Buffer sizing**: in-rate $x$, drain-rate $y$, idle $N$ → required depth; how **backpressure** changes it
- Outstanding-reads sizing: block reads memory with RTT $x$ → in-flight reads (= buffering) to sustain line rate
- **Scheduling / queueing**: [Networking Datapaths](./networking.md#scheduling-and-queueing)
- `set_clock_groups -asynchronous`: tells STA not to time paths between the listed clocks
- Endianness-conversion FIFO (big ↔ little); fast→slow vs slow→fast

### Clock Domain Crossings

- Clock domain: all DFFs in each clock domain run on the same clock
- Signals that cross clock domains will likely cause timing violations
- Asynchronous signals also cause timing violations in a similar manner
- On a timing violation, output may get the right value, wrong value, or become metastable (value between 0 and 1 that resolves randomly)
    - May cause system-wide failure

#### Metastability

If the time it takes for a metastable node to resolve is greater than setup slack (negative slack),
then system-wide failure occurs.

- Quantitatively measure with MTBF: average time between two failure-causing instances of metastability

$$
\text{MTBF}(t_{\text{slack}}) = \frac{e^{\frac{t_{\text{slack}}}{C_0}}}{C_1f_{\text{clk}}f_{\text{data}}}
$$

- Increases exponentially with slack
- Maximize by synchronizing asynchronous inputs

## Key facts

- CDC: signal generated in one clock domain sampled in another
    - Data edge can land inside the capture flop's setup/hold window, causing a violation → metastability
    - Metastability: flop output hangs or oscillates for an unbounded settle time
    - Downstream fanout gates interpret differently → incoherent/garbage/non-reproducible state
    - Can still occur if same frequency but different phase
- Synchronize by signal type:
    - Single bit → 2-FF synchronizer
        - Level stays stable enough for dest clock to sample it, held for many dst-clk cycles
        - Pulse can either be missed (fast → slow clk) or double counted (slow → fast)
            - Toggle + edge-detect
                - src: flip a toggle FF every input pulse `tgl ^= pulse`
                - dst: pulses when synced toggle changes level (edge) `sync[1] ^ sync[2]`
                - Data loss if src has back-to-back pulses faster than 2 dst clks
            - req/ack handshake
                - 2-phase toggle: idle/complete when `req == ack`
                - src toggles `req` to send an event, then waits
                - dst syncs `req`; change generates a pulse, then dst sets `ack = req`
                - src syncs `ack`; when `ack == req`, another event may begin
                - Lossless with one event outstanding; both crossings use 2-FF synchronizers
                - Event spacing ≈ one round trip ≈ 2 dst clks + 2 src clks
            - Async FIFO
                - One-entry FIFO/mailbox ≈ 2-phase handshake: one event outstanding, round-trip-limited
                - Depth >1 queues multiple events → absorbs bursts; source backpressured only when full
                - While not full/empty: up to one write/src clk + one read/dst clk
                - Use for frequent/bursty events or payloads; costs storage + Gray pointers + synchronizers
                - Optimizing FIFO latency
                    - First ask if CDC can be removed; faster dst clk reduces wall-clock sync latency
                    - FWFT/show-ahead: async-read storage, or automatic prefetch from sync-read RAM
                    - Shallow register/distributed-RAM FIFO instead of BRAM → lower read latency, more area
                    - Cummings' style #1 (synchronized pointers) with combinational current-pointer flags → deassert full/empty ~1 local clk earlier; comparator/glitch/timing cost
                        - Deassert affects sync term (1 cycle earlier), assert affects non sync term (same latency)
                    - Cummings' style #2 → async pointer comparison + async flag assert/sync deassert; harder CDC/STA, specialized use
    - Multi-bit counter/pointer → **Gray code** (1 bit changes at a time, multiple causes skew)
        - src: convert bin to gray `bin <= bin + 1'b1; gray <= (bin + 1'b1) ^ ((bin + 1'b1) >> 1)`
        - dest: 2-FF sync gray then convert gray to bin `bin[MSB] = gray[MSB]`, then `bin[i] = bin[i+1] ^ gray[i]`
        - Has to increment by ±1
    - Bus / data → req/ack handshake or async FIFO
        - req/ack handshake: keep data stable for entire req/ack handshake (MCP)
        - Async FIFO: for continuous throughput (back-to-back data, bursts)
            - Use dual-port RAM with different write and read clocks
            - Convert wr and rd pointers to gray code
            - Full: wr would collide with synced rptr
            - Empty: rd caught up to synced wptr
            - May be conservative/pessimistic but never wrong
            - Depth: worst-case backlog = how much producer writes − how much consumer drains over burst window
                - $D = (r_{wr} - r_{rd}) \times T_{burst}$, then round up + margin (power of 2 for gray pointers)
                - When $r_{wr} \leq r_{rd}$, steady rate mismatch adds no backlog; still size for bursts + control/sync latency
                - Deeper FIFO accepts back-to-back writes until full; gain over handshake depends on depth/clocks/traffic
                - $B = r_{wr} \times T_{burst}$ where $B$ is burst size
                - If backpressure allowed, only have to size for max in-flight before backpressure takes effect
- MTBF
    - Higher clock and data-toggle rates → lower MTBF
    - 2-FF synchronizer so that first flop's output gets a full cycle to settle before second flop samples it → minimize arrival time, maximize slack
    - Resolution time of $N$-FF synchronizer is the sum of each stage's slack: $\approx (N-1)(T_{clk} - T_{clk2q} - T_{setup})$
- Buffer sizing: rate mismatch
    - Depth = peak backlog = accumulated (in − drain) over the window producer outruns consumer
    - Idle-N (consumer stalls $N$ cyc): $D = xN$ (drain stops) or $D = (x - y)N$ (drain partial)
- Outstanding-reads / latency-hiding (Little's law)
    - Size buffer depth to hide end-to-end latency: rate × $L$
    - Rate in words/cycle, $L$ cycles from initial rd/pop to when consumer sees data
- Backpressure (applies to both)
    - Almost-full = assert at $\text{DEPTH} - N$ (not full); need to reserve slot for max in-flight
    - $N$ = in-flight during stop loop = $x \cdot L_{loop}$; $\text{DEPTH} = N + W$ ($W$ = burst-tolerance knob, min 1)
        - Pipelined reads from a memory with read latency $L$: size the output FIFO to $L+1$
    - Fire-and-forget i/f: $N = x \cdot L$ (can't recall) → expensive
    - rdy/vld i/f: $N$ shrinks to ready-path latency, but long timing path
    - Tradeoff: backpressure trades throughput for area

## Standard questions

- Causes and fixes for clock domain crossings; metastability
- What a synchronizer's MTBF depends on
- How many flops a synchronizer needs
- Cross a level, a pulse, or back-to-back events between clock domains, fast to slow and slow to fast
- Cross a multi-bit bus between asynchronous clock domains
- Gray code applications
- Convert between binary and Gray code
- Constrain clock-domain crossings for timing analysis
- Decode rotation direction from two quadrature sensors, with and without a system clock
- Design a synchronous FIFO, then make it asynchronous
- Detect data loss when passing a queue between clock domains
- Find the maximum input rate of a width converter that feeds a faster clock domain
- Size a FIFO for a bursty producer and a slower consumer
- Size a buffer with and without backpressure
- Handle overflow when the producer can't be stopped
- Size a FIFO that hides a memory's read latency
- Size outstanding reads to sustain bandwidth across a memory or PCIe round trip

## References

- Clifford E. Cummings, "Clock Domain Crossing (CDC) Design & Verification Techniques Using SystemVerilog", SNUG Boston, 2008
- Clifford E. Cummings, "Simulation and Synthesis Techniques for Asynchronous FIFO Design", SNUG San Jose, 2002 (FIFO style #1)
- Clifford E. Cummings and Peter Alfke, "Simulation and Synthesis Techniques for Asynchronous FIFO Design with Asynchronous Pointer Comparisons", SNUG San Jose, 2002 (FIFO style #2)
