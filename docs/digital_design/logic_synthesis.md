# Logic and Synthesis

## Essentials

- Combinational vs sequential logic: definitions and examples (mux/adder vs FF/FSM)
- **Blocking (`=`) vs non-blocking (`<=`)**: which block each goes in, what breaks if swapped, and simulator event scheduling
- **Draw the circuit** from a given `always` block (especially blocking misused in `always_ff`)
- **LUT** = truth table in SRAM; an $n$-input LUT realizes *any* $n$-input function; count LUTs for a function
- **Distributed RAM vs BRAM**
- **Latch vs DFF**; **causes of inferred latches**; why they're bad on FPGA
- Build gates from a **2:1 mux**
- FPGA vs ASIC vs processor

## Depth

- Sorting/compare networks from primitives (e.g., a sorter built from 2-input min/max cells)

### ASIC vs FPGA vs Processor

|  | ASIC | FPGA | Processor |
| -------- | ---- | ---- | --------- |
| Performance | High | Medium | Low |
| Power Consumption | Low | Medium | High |
| Flexibility | None | Somewhat | General purpose |
| Design Process | Difficult, long | Medium | Easy, quick (software) |
| Cost | Cheaper for large volumes | Cheaper for small volumes | Cheapest (mass-produced) |

- NRE means non-recurring engineering: research, design, develop, test before manufacturing
- ASIC has high NRE and manufacturing costs (from masks), amortized over volume
- FPGA has programmable interconnect and LUTs
    - vs ASIC: shorter wires, custom transistors make for faster and lower power, but not reconfigurable
    - vs CPU: FPGA faster + deterministic low latency (no OS/ISA fetch-decode overhead, parallel); but CPU cheaper, quickest to design, most flexible

## Key facts

- Combinational logic: output is function of current inputs, settles after propagation delay within the same cycle
    - Mux: **parallel select** → `case`, single ternary, `in[sel]` (one balanced mux)
    - **Priority select** → `if/else if`, chained ternary, repeated `=` (last wins) → mux chain; only when you *want* first-match (arbiter)
    - One-hot → priority never fires, collapses to parallel; tell tool with `unique` (e.g. `unique case (sel)` or `unique case (1'b1)`)
        - Output undefined if multiple branches true for `unique case (1'b1)`
    - Rule of thumb: case = parallel, if/else = priority → mux uses `case`/`in[sel]`, arbiter uses if/else
- Sequential logic: output depends on current inputs and stored state which updates on clock edge

    ```verilog
    always_ff @(posedge clk or posedge rst)
        if (rst)      count <= 2'd0;
        else if (en)  count <= count + 1'b1;
    ```

    ```mermaid
    stateDiagram-v2
        [*] --> S0 : rst
        S0 --> S1 : en=1
        S1 --> S2 : en=1
        S2 --> S3 : en=1
        S3 --> S0 : en=1 (wrap)
        S0 : S0 (00)
        S1 : S1 (01)
        S2 : S2 (10)
        S3 : S3 (11)
    ```

    - Self loops implied
- **Blocking vs non-blocking**: golden rule: `always_ff` → `<=`, `always_comb` → `=`
    - `=` immediate (next line sees new value); `<=` samples RHS now, updates LHS at end of timestep (NBA region) → all flops sample together on edge
    - `=` in `always_ff` → collapses pipeline stages (data ripples through all in 1 clk)
    - `<=` in `always_comb` → reads stale (old) values + extra delta cycle
    - Two orthogonal axes: `always_(ff|comb)` = intent-check to synth; `=`/`<=` = sim update scheduling. Pairing is the 90% case, not a language rule
    - Flop inferred when a value must survive across the edge (not from `=` vs `<=`); no guaranteed compiler warning for the swap → rely on lint
        - On both LHS and RHS of equation
        - LHS only but drive an output/used next cycle (`q <= d`)
- Example circuit

    ```verilog
    always_ff @(posedge clk) begin
        x <= a & b;
        y <= x | c;
        z <= y;
    end
    ```

    - `((a & b -[FF]-> x) | c -[FF]-> y) -[FF]-> z`
    - 3 flops, 2 gates
    - 3 cycle latency from a/b to z, 2 cycles from c
- For a $K$-input LUT, $N$-input combinational logic requires $\lceil (N-1)/(K-1) \rceil$ LUTs
    - $K$ inputs for first LUT then chain
    - 1 LUT per output bit
    - Mux: count both data and sel bits as input
    - Worst case for any arbitrary/random function of $N$ inputs
        - Shannon: $2^{N-K}$, add level to binary tree each time
        - Pure lookup table often mapped to BRAM/distRAM instead of LUTs
- **distRAM vs BRAM**: distRAM: made of LUTs, async/comb read, tiny, good for small FIFOs/shift-regs. BRAM: dedicated, registered (≥1-cycle) read, big, true/simple dual-port.
    - LUT is $2^K$ SRAM with 2 modes: logic mode (read only) and RAM mode (writable at runtime, add sync write port) → fewer LUTs than building memories from flops
    - BRAM can read or write from each port with their own clock
- **Inferred latch**: comb block where a signal isn't assigned on every path (missing `else`/`default`) → tool keeps old value via latch. Fix: default-assign at top or complete all branches
    - Latch = level-sensitive (transparent while en high) vs flop = edge-triggered; flop ≈ 2 latches (master-slave) → ~2x area
    - `always_latch` = intentional latch (self-documenting, no warning); inferred = same HW but accidental in `always_comb`
    - ASIC latch uses: glitch-free clock gating, latch register-files (1/2 area), time-borrowing pipelines
    - Avoid on FPGA: no native latch → built from LUT-feedback, breaks STA/time-borrowing. FPGA clock-gating uses flop clock-enable, not latches
- Build gates from 2:1 mux: draw truth table, building blocks are `!`, `&`, `|`, write in ternary first
    - `a ^ b = a ? (b ? 0 : 1) : b`
- FPGA design flow (see also [FPGA Architecture, Tools and Power](./fpga_tools_power.md))
    - Synthesis: RTL → netlist of device primitives + timing constraints
        - FPGA primitives: LUTs, FFs, memory → distRAM/BRAM, arithmetic → DSP, carry-chains
    - Map: group LUTs + FFs into slices/CLBs; decide what goes in BRAM vs distRAM
    - Place: assign each packed primitive to a physical location, minimizing route lengths
    - Route: allocate the programmable interconnect to wire placed cells
    - STA: iteratively check setup/hold against constraints across all paths until slack ≥ 0 at target Fmax
    - Bitstream gen: serialize LUT contents + routing config and load into SRAM

## Standard questions

- Transistors
- RC circuits
- Combinational vs sequential logic, with examples
- Find the Boolean expression for a truth table
- Implement gates (AND, NOR, etc.) from 2:1 multiplexers
- Implement a buffer and inverter from a NAND or XOR gate
- Build a sorting network from two-input compare-and-swap cells
- What goes wrong with a combinational feedback loop
- Difference between a latch and DFF
- Draw and compare the waveforms for a latch and DFF
- Applications of latches
- Causes of inferred latches
- What an inferred latch becomes on an ASIC and on an FPGA
- Blocking vs non-blocking assignments, and what breaks when they're swapped
- Draw the circuit that a short piece of RTL describes
- Count the LUTs a function needs
- When to use distributed RAM vs block RAM
- ASIC vs FPGA vs processor, and when to pick each
