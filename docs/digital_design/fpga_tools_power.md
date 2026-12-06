# FPGA Architecture, Tools and Power

## Depth

### FPGA Design Process

<figure markdown>
  ![FPGA Pictures](../assets/fpga_pics.png)
  <figcaption>(Left) FPGA Design Process; (Right) 3-Input LUT</figcaption>
</figure>

1. **Synthesis:** break logic into LUTs
    - A $n$-input LUT can make any $n$-input function, combinational or sequential
2. **Mapping/placing:** place LUTs into CLBs such that
    - Connected LUTs are close to each other
    - Critical path is approximately minimized
3. **Routing:** connecting logic blocks together
    - Uses programmable switches: NMOS acts as conductor when the configuration bit (part of bitstream) is 1, connecting the tracks
    - Connects CLBs with segments of varying lengths
        - Shorter segments minimize delay, noise, and crosstalk
        - Longer segments have extra capacitance and limited quantity, but minimize the number of segments needed
4. **Timing analysis:** looks for timing violations
    - Path delay is sum of all logic and wire delays

### Power Dissipation

#### Types of Power Dissipation

*Dynamic:* every time a node is switched from 0 to 1 or 1 to 0, some power is dissipated

$$
P_{dynamic} = \alpha fCV^2
$$

- $\alpha$ is the activity factor: probability a node will switch
- $f$ is the frequency
- $C$ is the capacitance
- $V$ is the voltage

*Static:* every transistor on the chip leaks, even when it is not doing anything

#### Power Dissipation vs Transistor Size

As digital circuits shrink (and chip voltages decrease):

- Dynamic power decreases: $V$ and $C$ decrease in dynamic power equation
- Static power increases: leakage current increases

#### Reducing Power Dissipation

- Custom chip
    - Turn off regions that are unused to reduce static power (dark silicon)
    - Multiple threshold libraries
- FPGA
    - Minimize area (less leakage, may allow for smaller FPGA)
- General
    - Lower voltage
    - Revise implementation (add instead of multiply, invert bus)
    - Pipelining: adding flip flops prevents glitches from propagating, which reduces glitch power
        - Disadvantage: flip flops use power, which places extra burden on the clock tree

## Standard questions

- Different types of power dissipation
