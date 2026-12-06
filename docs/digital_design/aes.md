# AES Hardware

## Essentials

- **Round structure**: `AddRoundKey` → (`SubBytes`, `ShiftRows`, `MixColumns`, `AddRoundKey`) × ($N_r - 1$) → `SubBytes`, `ShiftRows`, `AddRoundKey`; 10/12/14 rounds for 128/192/256-bit keys
- **SubBytes (S-box)**: 256-entry byte LUT → maps well to BRAM/LUT ROM, or compute in $GF(2^8)$ (inverse + affine) to save memory / mask it against power analysis
- **ShiftRows**: pure wiring/byte permutation (free in HW)
- **MixColumns**: $GF(2^8)$ matrix multiply → `xtime` (`<<1` + conditional `0x1B` reduce) + XORs
- **AddRoundKey**: XOR
- **KeyExpansion**: generate the round keys (precompute vs on-the-fly)

## Depth

- Unrolled + pipelined rounds (high throughput, 1 block/cycle, large area) vs iterative/folded (1 round/cycle, small, lower throughput)
- Modes and parallelism: ECB/CTR/GCM are parallelizable (pipeline-friendly); CBC encrypt is serial (feedback → can't pipeline across blocks)
- Throughput = $\frac{\text{block bits} \times f}{\text{cycles per block}}$; balance pipeline depth vs Fmax
- Side-channel awareness: constant-time S-box (avoid data-dependent timing), masking
- Verify against known-answer test vectors (NIST KATs)

## Standard questions

- Implement each AES round operation in hardware, and estimate its cost
- Pipeline AES rounds for throughput
- Choose between iterative and unrolled AES for an area or throughput target
- Explain how the cipher mode limits pipelining
- Compute an AES core's throughput from its clock and cycles per block
- Choose between precomputed and on-the-fly round keys
- Implement constant multiplication in $GF(2^8)$
- Explain side channels in AES hardware, and their countermeasures
- Verify an AES implementation

## References

- NIST, [*Advanced Encryption Standard (AES)*](https://csrc.nist.gov/pubs/fips/197/final), FIPS 197, 2001, updated 2023
- NIST, [*CAVP Testing: Block Ciphers*](https://csrc.nist.gov/projects/cryptographic-algorithm-validation-program/block-ciphers), with the AES known-answer test vectors
