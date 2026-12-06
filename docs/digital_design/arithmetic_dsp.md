# Arithmetic and DSP

## Depth

### Arithmetic Circuits

#### Adders

##### 1-bit adders

- *Half adder:* two 1-bit inputs, 2-bit output
- *Full adder:* half adder + carry in and out

##### Multi-bit adders

There are several types of carry propagate adders:

*Ripple-carry (slow):* chain of full adders that bitwise add N-bit inputs

- Delay: $t_{ripple} \approx Nt_{FA}$, where $t_{FA}$ is the delay of a full adder
    - Proportional to N
- FPGAs are optimized for ripple carry adders, so faster than other implementations when $N ≤ 16$

*Carry select (less slow):* calculate higher-order bits for both cases of carry-in, then select correct case when carry in is available

- Requires more hardware, but slightly faster than ripple-carry adders

*Carry-lookahead (fast):* compute carry out for $k$-bit blocks using generate and propagate signals

- $G_i = A_iB_i$
    - $G_{3:0} = G_3+P_3(G_2+P_2(G_1+P_1G_0))$
- $P_i = A_i+B_i$
    - $P_{3:0} = P_3P_2P_1P_0$
- $C_{out} = G_{in} + P_{in}C_{in}$
- Delay of 4-bit adder: $4 t_{PD}$, where $t_{PD}$ is the delay of a single AND/OR gate
    - All $G,P$ terms available in $t_{PD}$
    - $C$ terms (sum of products) available in $2t_{PD}$
    - Results from full adder (sum, no carry out) available in $t_{PD}$
- Not very scalable, so typical to make a N-bit CLA out of smaller $k$-bit CLAs
    - Delay: $t_{CLA} = t_{pg} + t_{pg\_block} + \frac{N}{k-1}t_{AND\_OR} + kt_{FA}$
        - $t_{pg}$: delay to generate all $G_i,P_i$
        - $t_{pg\_block}$: delay to generate all $G_{i:j},P_{i:j}$ for every $k$-bit CLA
        - $t_{AND\_OR}$: delay from $C_{in}$ to $C_{out}$ of the final AND/OR gate in a $k$-bit CLA
        - $t_{CLA} = 4\log_4(N)t_{PD}$
            - Proportional to $\log N$

    ![Untitled](../assets/large_cla.png)

#### Miscellaneous Arithmetic Circuits

- *Subtractor:* take two's complement of second input
- *Equality comparator:* bitwise XNOR
- *Less than comparator:* subtractor; last (sign) bit is 1 when A < B
- *Shift less than:* all 0's, except LSB is result of less than comparator (A < B)
- *Shifters:* arithmetic shifters (`<<<` `>>>`) are the same as logical shifters (`<<` `>>`) except the right arithmetic shift is sign extended
- *Division:* most complex, always use multi-cycle dividers in practice

#### Multipliers

Multiplication is a complex operation: avoid if possible

- Add instead of multiply: $7 \times 2 \rightarrow 7 + 7$
- Shift instead of multiply for powers of 2: $7 \times 2 \rightarrow 7 << 2$

*1-bit x N-bit:* AND operation

*N-bit x N-bit:* sum of shifted 1-bit x N-bit for each bit in the second term (long multiplication method)

*Large multiplier:* constructed out of smaller N-bit x N-bit multipliers

- Let $A$ be a $2N$-bit number, with $A_H$ being the upper N bits and $A_L$ being the lower N bits.
Let $B,B_H,B_L$ be defined a similar matter. Therefore,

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
- Arithmetic operations: align decimal then perform as usual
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
- Floating point: higher dynamic range of representable values
    - Not synthesizable unless explicitly accounted for; useful for simulation

## Standard questions

- Different types of adders
- Hardware multiplication and alternatives
