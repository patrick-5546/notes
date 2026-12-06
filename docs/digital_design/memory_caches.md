# Memory and Caches

## Essentials

- **Memory types** — DRAM vs SRAM vs ROM; on FPGA: BRAM, distributed RAM
- **BRAM basics** — synchronous read (≥ 1 cycle), true or simple dual-port, configurable width × depth; build wider or deeper memories by tiling
- **Hash and lookup** — integer-key map via parallel compare across BRAMs; handle collisions
- **Pipelined memory access** — read latency $L$ → schedule requests, track the ones in flight, return them in order

## Depth

### Memory

- Types
    - DRAM: volatile, capacitor, dense, needs refresh → attached to an FPGA for slower bulk storage
    - SRAM: volatile, cross-coupled inverters, fast → LUTs, distributed RAM, BRAM
    - ROM: nonvolatile, read-mostly → holds the bitstream that configures the SRAM cells at power-up
- Sizing: BRAM count for a given key and value width and depth; cycles; fit on a target device

### Pipeline Hazards

- RAW: forward (bypass) the write to the read, or stall the read until the write commits
    - Stalling causes bubbles, and requires backpressure support when a read requests an in-flight write's address
    - Read and write to the same address in the same cycle: BRAM read-during-write behavior is configurable (read-first or write-first); add a bypass mux if you need the new data
- WAR and WAW: not a problem for in-order single-port access
- Structural: resource conflict → arbitrate, use a dual-port memory, or guarantee 1 operation per cycle

### Error Correction

ECC detects or corrects bit flips, to protect BRAM and links: parity vs Hamming vs SECDED.

- Parity (1 bit): XOR over the data → even or odd parity; detects any odd number of flips, misses an even number; cheapest
- SECDED ($r + 1$ check bits for $n$ data bits, with the smallest $r$ where $2^r \geq n + r + 1$): corrects 1, detects 2; standard for memories like DRAM and BRAM
- CRC: detects an error in a frame; not ECC, which handles an error in a word
    - Requires retransmitting, which adds (variable) latency
    - Better at detecting than parity

### Caches

- Direct-mapped vs set-associative vs fully associative
- Offer temporal (recently accessed in cache), and spatial (multi-word blocks) locality
    - Instructions tend to be more spatial, data could be both
    - To better support temporal: decrease block size and number of sets, or increase associativity
        - Block size: number of bytes per cache line
        - Associativity: number of cache lines per set
    - Memory mountains
        - Temporal: levels, based on which level of cache can fully contain the working set
        - Spatial: throughput decreases with increasing stride length until stride length ≥ block size
- Address → tag, index, offset; compare the tag to find a match
- Misses: cold → prefetch; capacity → bigger cache; conflict → more associativity
- Replacement: LRU, pseudo-LRU, FIFO, random
- Write policy
    - Hit: write through (cache and memory) vs **write back** (cache only, dirty bit, flush on evict)
        - Write through is good for synchronization, write back is faster when modifying same cache line multiple times
    - Miss: **write allocate** (fetch the line first) vs write no allocate (write straight to memory)
- Optimize for AMAT $= \text{hit time} + \text{miss rate} \times \text{miss penalty}$; use multiple levels to balance
- Variable hit and miss latency is non-deterministic
- Amdahl's law: speedup = $\frac{1}{(1-a) + \frac{a}{k}}$, where $a$ is the fraction of execution time sped up by $k$ times
    - Increasing associativity decreases conflict misses, but decreases performance (specifically lookup and replacement times)

## Key facts

- **distRAM vs BRAM**: distRAM: made of LUTs, async/comb read, tiny, good for small FIFOs/shift-regs. BRAM: dedicated, registered (≥1-cycle) read, big, true/simple dual-port.
    - A LUT's SRAM ([FPGA Design Process](./fpga_tools_power.md#fpga-design-process)) has 2 modes: logic mode (read only) and RAM mode (writable at runtime, add sync write port) → fewer LUTs than building memories from flops
    - BRAM can read or write from each port with their own clock
- Tiling for depth adds read decode logic and an N:1 output mux → may have to pipeline
- Mapping a key to a value
    - Direct-indexed: use the key as the address; use when the key space is small or dense
    - Hashed table: hash the key into a narrow index, then compare the stored key with the key (store the key, value, and valid)
        - Open addressing: on a miss, probe the next slot
        - Cuckoo hashing: 2 hash functions and tables; parallel reads give deterministic latency, as the data is in one of them; on insert, if the slot is occupied, relocate to the other table
        - Perfect hashing: precompute the hash for a **static** key set → 0 collisions, 1 probe, fixed worst-case $O(1)$ latency
            - Still store and compare the key, to reject inputs outside the set
            - Use when the key set is known at compile time (symbol table, protocol decode) → deterministic pipeline latency
    - CAM: replicate the key compare across N BRAM banks → 1-cycle compare of N candidates; priority-encode the hit
        - Key → CAM → (address → RAM →) value
        - Use case: a small table that needs a guaranteed 1 cycle, or wildcard, prefix or range mapping
        - Like a cache's tag compare
- BRAM read latency $L$ can be > 1; to pipeline the reads:
    - Shift register for valid and metadata
    - Backpressure: size the output FIFO as in [Clock Domain Crossing and FIFOs](./cdc_fifos.md#key-facts)
- URAM: large 288 Kb hard block, but fixed width, single clock, and dual-port by doing port A's operation then port B's in each cycle (B reads A's write; B's write wins)

## Standard questions

- Memories
    - Compare SRAM, DRAM and ROM
    - When to use distributed RAM vs block RAM
    - Build a wider or deeper memory from block RAMs
    - Size a table in block RAM: block count, latency and device fit
- Lookup
    - Design a key-value lookup in on-chip memory, with collisions and misses
    - Choose between direct indexing, hashing and a CAM
    - Scale a lookup to a higher line rate, or to many more keys
    - Extend an exact-match lookup with range and masked matches, and live table updates
- Search
    - Find a value in a sorted memory in the fewest cycles
    - Find the unpaired value in a memory
- Pipelined access
    - Design a memory interface with a multi-cycle read latency that returns reads in order
    - Handle a read-after-write to the same address in a pipelined memory
    - Keep same-address read-modify-write updates correct at one per cycle
- Error correction
    - Compare parity, Hamming codes, SECDED and CRC
    - Count the check bits a SECDED code needs
    - Place ECC around a memory, and handle the errors it reports
- Caches
    - Compare direct-mapped, set-associative and fully associative caches
    - Split an address into tag, index and offset
    - Compare replacement policies
    - Compare write policies on a hit and on a miss

## References

- Ramkumar Ravi, *Discussion Session 9*, [CS/ECE 552: Introduction to Computer Architecture](https://pages.cs.wisc.edu/~david/courses/cs552/S12/), University of Wisconsin–Madison, Spring 2012: cache address fields, and direct-mapped and set-associative walk-throughs
