# SystemVerilog and FSMs

## Essentials

- SV vs Verilog: `logic`, `always_ff`/`always_comb`/`always_latch`, `enum` states, packed/unpacked, `for`-loops as generate/unroll
- **FSM design**: Moore vs Mealy, one-hot vs binary encoding, the 3 blocks (state reg / next-state comb / output comb)
- Write a clean FSM from vague requirements (sketch states → transitions → outputs → Verilog)
- **Mental synthesis**: read RTL, state what hardware it infers (e.g., comparators, priority encoders, flops, reduction logic)
- Common patterns: sequence/pattern detector, divisibility tracker
    - Handshake: ready/valid + skid buffer (registered `s_ready`, 2-slot, lossless backpressure)

## Depth

- **SV gotchas**: `casez`/`casex`, `case inside`, full vs parallel case, X-propagation

### SystemVerilog

- Types of modules
    - Behavioral: describe what module does (gate level)
    - Structural: describe how it is built from simpler modules (instantiates other modules)
- Unlike regular Verilog, SystemVerilog supports OOP and generate statements
    - Generate statements are for readability; they don’t change hardware implementation

## Key facts

- **SV vs Verilog**
    - `logic` replaces `wire` (set with `assign`) and `reg` (set in `always` block)
        - `wire` (net) still needed for multi-driven net / tristate bus
            - Driven by continuous assignment with `assign` or gates/module ports, otherwise it goes to `z` (high-impedance)
        - `logic`/`reg` (variable) retains last assigned value, can be driven procedurally; one drive
    - `always_(ff|comb|latch)` adds checking for these constructs, SV only
        - `always_comb` errors if it infers latch or flop
    - `enum` states, SV only: `typedef enum logic [1:0] {IDLE, WRITE, READ} state_t;`
        - Automatically assigns number incrementing by 1 starting at 0
        - Waveforms show state names
        - Can't assign an out-of-range value silently like with `localparam`
    - Arrays: packed `logic [7:0] mem`; unpacked `logic mem [0:7]` (conventionally ascending so `mem[0]` is first element)
        - `logic mem [8]` syntax is SV only
        - Packed means bits are contiguous: buses, numbers → arithmetic/slicing
            - `logic [3:0][7:0] a;` == `{ a[3][7:0], a[2][7:0], a[1][7:0], a[0][7:0] }`
        - Unpacked usually for memories/regfiles
        - Declaration: `type [packed_outer]...[packed_inner] name [unpacked_outer]...[unpacked_inner];`
        - Indexing: `name[unpacked_outer]...[unpacked_inner][packed_outer]...[packed_inner]`
    - Structs, SV only
        - Packed: `typedef struct packed {logic f1; logic f0;} struct_t;`
            - When you need to address struct altogether for arithmetic/slicing/saving
        - Unpacked: `typedef struct {logic f1; logic f0;} struct_t;`
            - Logically group signals, synthesis flattens it to individual fields
    - `for` loops
        - In `always_(comb|ff)`: unrolled at elaboration, bounds must be static to be synthesizable (procedural-for)

            ```verilog
            always_comb begin
                for (int i = 0; i < 4; i++) begin
                    y[i] = a[i] & b[i];
                end
            end
            ```

            - Only procedural statements: manipulate existing signals, no `assign`/`always`/modules/`logic`
            - Can carry a sequential dependency across iterations via blocking assignments

        - In `generate`: instantiate N copies of module/logic (generate-for)

            ```verilog
            generate
                for (genvar g = 0; g < 4; g++) begin : g_adders
                    adder u_add (.a(a[g]), .b(b[g]), .y(y[g]));
                end
            endgenerate
            ```

            - `generate`/`endgenerate` wrapper implied if using `genvar` variable, but best practice to include
            - Each iteration must be independent
- **Moore vs Mealy**: Moore output = f(state) only (registered-ish, glitch-free, +1 state for latency); Mealy output = f(state, input) (fewer states, faster reaction, can glitch). Pick Moore when you need clean/registered outputs, Mealy when latency-critical.
    - Moore is subset of Mealy where inputs are ignored
    - Moore outputs can still glitch on state bits if not gray code
- **FSM hygiene**: default-assign outputs + `next_state` to avoid latches; register outputs if you need them glitch-free.
    - Could add default case to `next_state` logic for illegal state recovery or to not error on `unique case`

    ```verilog
    typedef enum logic [1:0] {IDLE, S1, S2} state_t;
    state_t state, next_state;

    always_ff (@posedge clk) begin
        if (rst) state <= IDLE;
        else state <= next_state;
    end

    always_comb begin
        next_state = state;
        case (state)
            IDLE: if (go) next_state = S1;
            S1: next_state = S2;
            S2: next_state = S1;
        endcase
    end

    always_comb begin
        done = '0;
        case (state)
            S2: done = '1;  // Moore, output only depends on state not inputs
        endcase
    end
    ```

- **Encoding**: one-hot: 1 FF/state, fast next-state (cheap on FPGA, FF-rich), great ≤ ~16 states; binary: $\lceil \log_2 N \rceil$ FFs, more decode logic. Gray for counters that cross domains (see [Clock Domain Crossing and FIFOs](./cdc_fifos.md)).
    - Synthesis tool picks encoding for `enum`
- SV best practices
    - Use `case inside` instead of `casex`/`casez` as wildcards only apply to case items, not expressions
        - `x` on the case expression matches anything
        - `casez` doesn't support ranges like `[16'h0000:16'h0FFFE]` for when ranges are bit-aligned
    - Use `unique`/`priority` case instead of `full`/`parallel`, runtime sim check so sim and synth stays consistent
        - `unique` is `full` and `parallel`; `priority` is just `full`
        - `unique` is only 1 case matches, `priority` is defined behavior for at least 1
    - Reduce chance of x's by: resetting states, avoiding `casex`, using `unique`/`priority`, run X-prop
        - Sim could be optimistic and hide x's: `if (x)` takes else → defined value
        - Sim could be pessimistic and spread x's: `x ^ x` = X in sim but 0 in HW

## Standard questions

- SystemVerilog vs Verilog
    - Purpose of for loops in SystemVerilog
- SystemVerilog case gotchas: `casex`, full vs parallel case, `unique` and `priority`
- How simulation can hide or spread X values
- Implement DFFs (synchronous and asynchronous reset, enable) and latch in Verilog
- Mentally synthesize a given RTL module, find its critical path, and spot bugs that lint and synthesis don't flag
- Scale a parallel compare-and-select block to many more entries
- Difference between a Mealy and Moore FSM
- How to select between a Mealy and Moore FSM
- One hot vs binary FSM state encodings
- Recover an FSM from an illegal state
- Turn a loosely specified behavior into an FSM and RTL
- Detect a bit pattern in a serial stream, with or without overlap, or despite bit errors
- Lock onto frame boundaries in a continuous bitstream
- Track whether a serial binary number is divisible by a constant
- Detect palindromes in a symbol stream
- Debounce a noisy input
- Draw the state diagram of an elevator controller
- Design a controller FSM for a device with sensors and safety interlocks
- Design a round-robin arbiter
- Build a skid buffer for a ready/valid interface
- Implement malloc and free in hardware

## References

- Stuart Sutherland and Don Mills, "Standard Gotchas: Subtleties in the Verilog and SystemVerilog Standards That Every Engineer Should Know", SNUG Boston, 2006
