# Arithmetic and DSP

## Essentials

- **Multiply by a constant without a multiplier** — shift-and-add (`x*6 = (x<<2)+(x<<1)`)
- **Barrel shifter** — combinational shift or rotate by any amount in one cycle; built from $\log_2 N$ mux stages
- **Adders** — half and full adders; ripple-carry, carry-select and carry-lookahead
- **FIR filter / convolution** — $y[n] = \sum_k h[k] \cdot x[n-k]$; taps = multiply-accumulate (MACs, DSP slices)
- **Fixed-point vs floating-point** — when each is used on FPGA

## Depth

### Arithmetic Circuits

#### Adders

##### 1-bit adders

- *Half adder:* two 1-bit inputs, 2-bit output
    - `s1 = a ^ b`; `c1 = a & b`
- *Full adder:* half adder + carry in and out
    - 2 half adders + an OR of their carries: `sum = s1 ^ cin`; `c2 = s1 & cin`; `cout = c1 | c2`

##### Multi-bit adders

There are several types of carry propagate adders:

*Ripple-carry (slow):* chain of full adders that bitwise add N-bit inputs

- `cout[i]` → `cin[i+1]`: the carry chain is the critical path
- Delay: $t_{ripple} \approx Nt_{FA}$, where $t_{FA}$ is the delay of a full adder
    - Proportional to N
- Area: proportional to N
- FPGAs are optimized for ripple carry adders, so faster than other implementations except for very wide adders
    - FPGAs have a dedicated fast carry chain

*Carry select (less slow):* calculate higher-order bits for both cases of carry-in, then select correct case when carry in is available

- Requires more hardware, but slightly faster than ripple-carry adders
    - Cheaper and simpler than CLA
- Split N bits into k blocks; pick k such that the mux ripple time equals the block add time
    - Later blocks are larger, so that they're done right when their carry arrives
- Delay: $\sqrt{2N}$; area: $2N$ (two adders per block)

*Carry-lookahead (fast):* compute carry out for $k$-bit blocks using generate and propagate signals

- Computes all carries directly from the inputs, instead of waiting for them to ripple
- $G_i = A_iB_i$
    - $G_{3:0} = G_3+P_3(G_2+P_2(G_1+P_1G_0))$
        - Flattened, $G_3 + P_3G_2 + P_3P_2G_1 + P_3P_2P_1G_0$ sacrifices width for less depth (delay)
- $P_i = A_i+B_i$
    - $P_{3:0} = P_3P_2P_1P_0$
    - XOR form: $P_i = A_i \oplus B_i$; sum $S_i = P_i \oplus C_i$, where $C_i$ is the carry into bit $i$
- $C_{out} = G_{in} + P_{in}C_{in}$
    - $C_2 = G_1 + P_1(G_0 + P_0C_0) = G_1 + P_1G_0 + P_1P_0C_0$: 2 levels of logic, an AND-OR tree
- Delay of 4-bit adder: $4 t_{PD}$, where $t_{PD}$ is the delay of a single AND/OR gate
    - All $G,P$ terms available in $t_{PD}$
    - $C$ terms (sum of products) available in $2t_{PD}$
    - Results from full adder (sum, no carry out) available in $t_{PD}$
- Area: a lot
- More relevant for ASICs and very wide adders: can't beat an FPGA's dedicated carry chain
- Not very scalable, so typical to make a N-bit CLA out of smaller $k$-bit CLAs
    - Typically $k = 4$
    - Delay: $t_{CLA} = t_{pg} + t_{pg\_block} + (\frac{N}{k} - 1)t_{AND\_OR} + kt_{FA}$
        - $t_{pg}$: delay to generate all $G_i,P_i$
        - $t_{pg\_block}$: delay to generate all $G_{i:j},P_{i:j}$ for every $k$-bit CLA
        - $t_{AND\_OR}$: delay from $C_{in}$ to $C_{out}$ of the final AND/OR gate in a $k$-bit CLA
        - Proportional to $N/k$, as the carry ripples between blocks
    - Multi-level lookahead (a tree of 4-bit CLAs): $t_{CLA} \approx 4\log_4(N)t_{PD}$, proportional to $\log N$

<figure markdown>
  ![32-bit CLA with 4-bit CLA blocks](../assets/large_cla.png)
  <figcaption>32-bit CLA with 4-bit CLA blocks, from Harris and Harris, Digital Design and Computer Architecture</figcaption>
</figure>

#### Miscellaneous Arithmetic Circuits

- *Subtractor:* take two's complement of second input
- *Equality comparator:* bitwise XNOR
- *Less than comparator:* subtractor; signed A < B when sign XOR overflow is 1; unsigned A < B when the carry out is 0 (a borrow)
- *Set less than:* all 0's, except LSB is result of less than comparator (A < B)
- *Shifters:* arithmetic shifters (`<<<` `>>>`) are the same as logical shifters (`<<` `>>`) except the right arithmetic shift is sign extended
- *Division:* most complex, always use multi-cycle dividers in practice

#### Multipliers

Multiplication is a complex operation: avoid if possible

- Add instead of multiply: $7 \times 2 \rightarrow 7 + 7$
- Shift instead of multiply for powers of 2: $7 \times 2 \rightarrow 7 << 1$
- Sums of shifts realize any constant multiply cheaply
    - Write the constant in binary; for each 1, add `x << ind`
    - Optimization: one less than a power of 2 is `(x << top_ind+1) - x`
    - CSD form minimizes the adder count: `num_terms - 1`

*1-bit x N-bit:* AND operation

*N-bit x N-bit:* sum of shifted 1-bit x N-bit for each bit in the second term (long multiplication method)

*Large multiplier:* constructed out of smaller N-bit x N-bit multipliers

- Let $A$ be a $2N$-bit number, with $A_H$ being the upper N bits and $A_L$ being the lower N bits.
Let $B,B_H,B_L$ be defined in a similar manner. Therefore,

    $$
    \begin{gathered}
    A = A_{2N-1}A_{2N-2}...A_0 = A_H \times 2^N + A_L \\
    B = B_{2N-1}B_{2N-2}...B_0 = B_H \times 2^N + B_L
    \end{gathered}
    $$

    - $2^N$ shifts left by N bits

- The product of $A$ and $B$ is

    $$
    A \times B = A_HB_H2^{2N} + (A_HB_L+A_LB_H)2^N + A_LB_L
    $$

    - $2N$-bit x $2N$-bit produces a $4N$-bit result

*Signed multipliers* subtract last number (two's complement) rather than add it

*Serial (multi-cycle) multiplier:*

``` text
P = 0
while B != 0:
    if B(0) == 1:
        P = P + A
    A = A << 1
    B = B >> 1
```

### Decimal Numbers

#### Fixed Point

Like decimal numbers but base 2. For example,

$$
101.01 = 1 \times 2^2 + 0 \times 2^1 + 1 \times 2^0 + 0 \times 2^{-1} + 1 \times 2^{-2} = 5.25
$$

- N-bit representation has $M$ integer bits (left of decimal point) and $N-M$ fraction bits (right of decimal point)
    - Q format, such as Q4.4 (Qm.n): an integer with an implied binary point at a fixed position
- Arithmetic operations: align decimal then perform as usual
    - Integer arithmetic; multiplication and division also handle rounding and saturation
    - Multiplication and division result in loss of precision

#### Floating Point

Binary scientific notation:

$$
\pm 1.m \times 2^i \Leftrightarrow \{\text{sign}\}1.\{\text{mantissa}\} \times \{\text{base}\}^{\{\text{exponent}\}}
$$

The floating point representation saves the sign, biased exponent, and mantissa fields of the number in binary scientific notation

- IEEE 754 single-precision (32-bits): 1 sign bit, 8 biased exponent bits, 23 mantissa bits
- IEEE 754 double-precision (64-bits): 1 sign bit, 11 biased exponent bits, 52 mantissa bits
- Bias exponent to be positive to circumvent the need for a signed exponent field
    - Bias is 127 for single-precision and 1023 for double-precision
    - Value $= (-1)^{\text{sign}} \times 1.\text{mantissa} \times 2^{\text{exponent} - \text{bias}}$
- Range
    - Largest positive: exponent is all 1s except LSB, mantissa is all 1s
    - Smallest positive: exponent is all 0s except LSB, mantissa is all 0s
- Special cases
    - Subnormal (smaller than what is normally possible): exponent all 0s, mantissa is interpreted as being preceded by 0
        - Smallest positive: mantissa is all 0's except the LSB

    | Number | Sign | Biased Exponent | Mantissa |
    | ------ | ---- | --------------- | -------- |
    | 0 | X | 00000000 | 00000000000000000000000 |
    | $\infty$ | 0 | 11111111 | 00000000000000000000000 |
    | $-\infty$ | 1 | 11111111 | 00000000000000000000000 |
    | NaN | X | 11111111 | non-zero |

Example: write $-58.25_{10}$ in 32-bit floating point

1. Convert decimal to binary: $58.25_{10} = 111010.01_2$
2. Write in binary scientific notation: $1.1101001 \times 2^5$
3. Fill in the fields
    - Sign bit: $1$ (negative)
    - Biased exponent: $127 + 5 = 132 = 10000100_2$
    - Mantissa: $110 1001 0000 0000 0000 0000_2$

#### Fixed vs Floating Point

- Fixed: simpler circuitry, smaller, less power consumption, cheaper
    - Fixed range and resolution ($2^{-n}$ for $n$ fraction bits); deterministic
- Floating point: higher dynamic range of representable values
    - Not synthesizable unless explicitly accounted for; useful for simulation
        - In hardware, relies on libraries
    - Relative precision, but high area, power and latency
    - Each operation: align exponents, operate, normalize, round, handle special cases

### FIR Filters

- A sliding weighted average; $h[0]$ multiplies the newest sample
- $N$ taps → $N$ MACs (parallel) or 1 MAC × $N$ cycles (serial)
- Pipelined MAC and systolic FIR for throughput
    - With parallel MACs, may need to break the adds into stages, which adds latency but keeps throughput, and may let you hit $F_{max}$
        - Systolic FIR: delay the samples through registers too, and register the partial sums between DSPs; latency grows with $N$, but no high-fanout input, so easier to time
        - Transposed FIR: broadcast each sample to every DSP, and register only the partial sums; low latency, but the input's fanout can limit $F_{max}$
- With symmetric coefficients, $h[k] = h[N-1-k]$, pre-adders in DSPs halve the multiplier count
    - $y[n] = \sum_{k=0}^{N/2-1} h[k] \cdot (x[n-k] + x[n-N+1+k])$ for even $N$; odd $N$ also adds the middle tap
- If the coefficients are static and nice, maybe use shift-add or CSD instead; but often just use the dedicated logic

## Key facts

- **Bit width from a symbol count** (base-$S$ packing) — $S$ symbols per position, $k$ positions → $S^k$ combinations → need $\lceil k \log_2 S \rceil$ bits
    - Character (ASCII) fields waste bits: 8 bits per character cover 256 values, but an alphanumeric character is 1 of 36 (A-Z and 0-9)
    - Repack as a base-$S$ integer: $v = \sum_i c_i S^i$, $c_i \in [0, S-1]$ → a dense code in $[0, S^k - 1]$
    - Example: a 4-character alphanumeric ID → $36^4 = 1{,}679{,}616$ → $\lceil 4 \log_2 36 \rceil = \lceil 20.68 \rceil = 21$ bits (vs 32 in ASCII) → saves 11 bits
    - A narrower field → less BRAM width and depth, and more candidates compared per cycle
- **Barrel shifter** = stages that each conditionally shift by 1, 2, 4, … $N/2$ (a mux per stage, controlled by a shift-amount bit); no clock, no loop
    - $N$ muxes per stage; each stage is one LUT level
    - Variations: logical or arithmetic shift right, rotate
    - 8-bit logical left shift:

        ```verilog
        logic [7:0] s0, s1, s2;
        assign s0  = shamt[0] ? {data[6:0], 1'b0} : data;   // or (data << 1)
        assign s1  = shamt[1] ? {s0[5:0], 2'b0}  : s0;
        assign s2  = shamt[2] ? {s1[3:0], 4'b0}  : s1;
        assign out = s2;
        ```

## Standard questions

- Multiplication and division
    - Hardware multiplication and alternatives
    - Multiply by a constant using only shifts and adds
    - Compute a small linear combination of inputs without a multiplier
    - Divide by a constant
- Shifters
    - Design a barrel shifter
    - Design a funnel shifter
    - Copy data between memories at an arbitrary byte offset and length
- Adders
    - Different types of adders
    - Add several 1-bit numbers with half and full adders
    - Derive a carry-lookahead adder's generate and propagate logic
- DSP
    - Map an FIR filter onto multiply-accumulates and DSP slices
    - Compare FIR filter structures in latency and timing
    - Optimize an FIR filter with symmetric or constant coefficients
    - Compute a moving sum or average over a sliding window
- Number formats
    - Choose fixed or floating point for an FPGA datapath
    - Encode a decimal number in IEEE 754 single precision
    - Multiply fixed-point numbers and rescale the result

## References

- David Money Harris and Sarah L. Harris, "Digital Building Blocks", chapter 5 of *Digital Design and Computer Architecture*, Morgan Kaufmann, 2007: the carry-lookahead adder figure and its delay equation
