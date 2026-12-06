# Memory and Caches

## Depth

### Memory

- Types: DRAM (volatile, capacitor), SRAM (volatile, cross-coupled inverter), ROM (nonvolatile)

### Caches

- Offer temporal (recently accessed in cache), and spatial (multi-word blocks) locality
    - Instructions tend to be more spatial, data could be both
    - To better support temporal: decrease block size and number of sets, or increase associativity
        - Block size: number of bytes per cache line
        - Associativity: number of cache lines per set
    - Memory mountains
        - Temporal: levels, based on which level of cache can fully contain the working set
        - Spatial: throughput decreases with increasing stride length until stride length ≥ block size
- Amdahl's law: speedup = $\frac{1}{(1-a) + \frac{a}{k}}$, where $a$ is the percentage of code sped up by $k$ times
    - Increasing associativity decreases conflict misses, but decreases performance (specifically lookup and replacement times)
- Write through is good for synchronization, write back is faster when modifying same cache line multiple times
