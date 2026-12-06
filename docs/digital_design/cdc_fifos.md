# Clock Domain Crossing and FIFOs

## Depth

### Clock Domain Crossings

- Clock domain: all DFFs in each clock domain run on the same clock
- Signals that cross clock domains will likely cause timing violations
- Asynchronous signals also cause timing violations in a similar manner
- On a timing violation, output may get the right value, wrong value, or become metastable (value between 0 and 1 that resolves randomly)
    - May cause system-wide failure

#### Metastability

If the time it takes for a metastable node to resolve is greater than setup slack (negative slack),
then system-wide failure occurs.

- Quantitately measure with MTBF: average time between two failure-causing instances of metastability

$$
\text{MTBF}(t_{\text{slack}}) = \frac{e^{\frac{t_{\text{slack}}}{C_0}}}{C_1f_{\text{clk}}f_{\text{data}}}
$$

- Increases exponentially with slack
- Maximize by synchronizing asynchronous inputs

## Standard questions

- Causes and fixes for clock domain crossings; metastability
- Gray code applications
