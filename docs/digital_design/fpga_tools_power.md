# FPGA Architecture, Tools and Power

## Essentials

- **Inside an FPGA** — LUTs, FFs, CLBs or slices, dual-port BRAM, hardened DSP (multiply and add), SERDES transceivers, I/O blocks, PLL or MMCM, **routing fabric**
- **Design flow** — synthesis → map → place → route → timing analysis → bitstream
- **Where clocks come from** — PLL or MMCM, external oscillators, clock-capable I/O; global clock trees
- **Constraints** — clock period (SDC or XDC), I/O pin assignment, false and multicycle paths
- **Power** — static vs dynamic; clock gating; reduce toggling

## Depth

### FPGA Design Process

<figure markdown>
  ![FPGA Pictures](../assets/fpga_pics.png)
  <figcaption>(Left) FPGA Design Process; (Right) 3-Input LUT</figcaption>
</figure>

1. **Synthesis:** break logic into LUTs
    - A $n$-input LUT can make any $n$-input function, combinational or sequential
        - It's a $2^n \times 1$ SRAM and a mux
        - FFs pair with LUTs in a slice
2. **Mapping/placing:** place LUTs into CLBs such that
    - Connected LUTs are close to each other
    - Critical path is approximately minimized
3. **Routing:** connecting logic blocks together
    - Uses programmable switches: NMOS acts as conductor when the configuration bit (part of bitstream) is 1, connecting the tracks
    - Connects CLBs with segments of varying lengths
        - Shorter segments minimize delay, noise, and crosstalk
        - Longer segments have extra capacitance and limited quantity, but minimize the number of segments needed
    - Switch boxes and segment lengths are often the real timing and area limiter
4. **Timing analysis:** looks for timing violations
    - Path delay is sum of all logic and wire delays

Tool fluency: run a basic Vivado or Quartus build, read a timing report, and bring up a simple system.

### On-Chip Debug

ILA or SignalTap (embedded logic analyzer), VIO or ISSP: a last resort vs catching bugs in simulation.

- The logic analyzer samples internal signals into on-chip BRAM on a trigger, and reads them out over JTAG
- Tradeoffs: extra logic, changes place and route (can hide the bug), limited visibility, depth limited by BRAM
- Could also route signals to physical pins and use an external logic analyzer (but uses pins)

### Event-Driven vs Cycle-Based Simulators

- **Event-driven** (Questa, VCS, Xcelium): event queue, evaluates on signal change → 4-state (0, 1, X, Z), full timing, SystemVerilog and UVM, gate level with SDF; slow; sign-off verification
- **Cycle-based** (Verilator): RTL → C++, one settled evaluation per edge, dependency-sorted → 2-state, no delays, glitches or X; 10–100× faster; synthesizable subset, C++ testbench; free, used in CI
    - Slower if it can't prove the dependency graph is acyclic: it schedules statically at compile time and treats a whole signal, vector or array as one node, so it iteratively re-evaluates until settled
- **Stratified queue** (per time step, in order): Active (blocking, combinational) → Inactive (`#0`) → **NBA** (apply `<=`) → Observed (assertions) → Reactive (testbench) → Postponed (`$strobe`)
    - Right-hand sides are sampled in Active and written in NBA → no `<=` races
    - Within a region, the order is arbitrary: blocking assignments to the same signal race
- **Cycle-based ≠ event-driven** when: X or Z (reset and initialization bugs hide as 0), glitches, `#delay`, asynchronous logic and CDC, races, gate level with SDF
- **Event-driven ≠ silicon**: X is a model, not real (optimism and pessimism); no metastability; no analog effects (IR drop, crosstalk, PVT)
    - Ladder: cycle-based → event-driven → gate level with SDF → silicon: fidelity ↑, speed ↓

### Power Dissipation

#### Types of Power Dissipation

Total power = dynamic + static.

*Dynamic:* every time a node is switched from 0 to 1 or 1 to 0, some power is dissipated

$$
P_{dynamic} = \alpha fCV^2
$$

- $\alpha$ is the activity factor: probability a node will switch
- $f$ is the frequency
- $C$ is the capacitance
- $V$ is the voltage

*Static:* every transistor on the chip leaks, even when it is not doing anything

- $P_{static} \approx I_{leak}V$; worsens at high temperature and with low-$V_t$ cells

#### Power Dissipation vs Transistor Size

As digital circuits shrink (and chip voltages decrease):

- Dynamic power decreases: $V$ and $C$ decrease in dynamic power equation
- Static power increases: leakage current increases

#### Reducing Power Dissipation

- Custom chip
    - Turn off regions that are unused to reduce static power (dark silicon)
        - Thermal and power limits prevent all blocks running simultaneously
    - Multiple threshold libraries
- FPGA
    - Minimize area (less leakage, may allow for smaller FPGA)
- General
    - Lower voltage
    - Revise implementation (add instead of multiply, invert bus)
    - Pipelining: adding flip flops prevents glitches from propagating, which reduces glitch power
        - Disadvantage: flip flops use power, which places extra burden on the clock tree

#### Low-Power Techniques

- Reduce **switching activity** $\alpha$
    - **Hierarchical clock gating** → stop clock-tree and flop toggles while state is idle; data is retained
        - Block or module level (coarse) → gate a whole idle subsystem; largest saving, simplest enable
        - Pipeline level → gate an inactive stage from its `valid` or stall state; preserve the control and state needed to restart
        - Register level (fine) → clock enable when a register would otherwise reload the same value; smaller saving vs gating overhead
        - ASIC → use a latch-based ICG cell: latch the enable while the clock is low, so it stays stable while the clock is high; never a raw combinational `clk & en`
        - FPGA → prefer the native FF clock enable; gate a regional or global clock only through dedicated resources such as `BUFGCE`, not LUT logic
    - **Operand isolation** → hold the inputs of an unused combinational block constant, so its internal nodes don't toggle
    - **Glitch reduction** → balance reconvergent paths, register late high-fanout controls; registers cost latency and area
    - Reduce unnecessary transitions: update only on change, encode high-activity buses and state appropriately, disable unused interfaces
        - Gray code for sequential counters; bus inversion (costs an extra invert bit, but invert if more than half of the bits would toggle); hold the bus when invalid
- Reduce **frequency** $f$ → dynamic power falls linearly, but latency rises and throughput falls
    - Run each block only as fast as required; separate frequency islands require CDC handling
    - Prefer one clock and clock enables when rates are related and a separate domain buys little
- Reduce **capacitance** $C$ → fewer and smaller gates and flops, shorter routes, lower fanout, narrower datapaths
    - Optimize the architecture first: resource sharing, right-sized counters and FIFOs, infer RAM instead of flop arrays
    - Don't minimize gate and flop count blindly → extra decode, routing, glitches, or a higher clock rate can consume more power; optimize switched capacitance from power reports
- Reduce **supply** $V$ → lowers dynamic ($V^2$) and static ($V I_{leak}$) power, but increases gate delay and reduces timing and noise margin
    - **DVFS** lowers $V$ and $f$ together: drop $f$ first, to provide timing headroom, then lower $V$; raise $V$ before raising $f$
        - Trades off power consumption against performance
    - **Multi-VDD** (voltage islands, power domains) → critical blocks use a higher $V$, noncritical blocks a lower $V$
        - Level shifter at voltage crossings (especially low $V$ → high $V$)
        - Voltage domains and clock domains are independent: a boundary may need level shifting, CDC, both, or neither
- Reduce **static (leakage) power**
    - **Power gating** → sleep transistors disconnect an idle domain; isolate outputs, retain the required state, and sequence shutdown and wake-up via UPF or CPF → leakage saving, but wake latency and inrush
    - Use high-$V_t$ cells on noncritical paths, low-$V_t$ only where timing requires it, and body bias where the process supports it
- **Memory low-power modes** (macro-specific; check the datasheet)
    - Clock or enable gating → stops accesses and dynamic power; contents retained
    - Light sleep or retention → reduced leakage, contents retained, short wake-up
    - Deep sleep → lower leakage and longer wake-up; retention may be partial or unsupported
    - Shutdown → lowest leakage, contents lost; reinitialize after power-up
    - Trade off leakage saving vs wake latency, state retention, transition energy, and simultaneous-bank inrush
- **Power analysis and sign-off** → use realistic toggle activity (SAIF or VCD), inspect clock-tree and memory power, then check IR drop, voltage droop, thermal limits, and power-state transitions

## Key facts

- Constraints
    - Also cover derived clocks, I/O timing and floorplanning
    - False path: a path that's never functionally sampled, or that crosses asynchronous domains
    - Multicycle path: data that can take multiple cycles to settle
- SERDES transceivers convert wide parallel fabric data to a high-speed serial line
    - PMA: analog serializer and deserializer
    - PCS: line coding, comma alignment, elastic buffer (absorbs the difference between the RX-recovered and local fabric clocks)
    - Minimize latency with a shallow or bypassed elastic buffer, and parse a packet as it deserializes
- Clock-capable I/O: special I/O for external clocks, which feed global and regional clock buffers

## Standard questions

- Architecture
    - Describe the building blocks inside an FPGA
    - Explain what limits timing and area on an FPGA
    - Explain where an FPGA's clocks come from
    - Explain what DSP slices and carry chains are for
    - Describe the parts of a serial transceiver
    - Decide what to revisit when an FPGA prototype becomes an ASIC
- Flow and tools
    - Walk through the implementation flow, and what can fail at each step
    - Constrain a design: clocks, I/O, false and multicycle paths
    - Debug and fix a timing failure after place and route
    - Choose between on-chip debug and simulation to find a bug
    - Compare event-driven and cycle-based simulators
- Power
    - Different types of power dissipation
    - Reduce dynamic power
    - Compare low-power techniques and their costs
    - Describe what a power-gated domain needs at its boundary
    - Check that a power optimization reduced real power
