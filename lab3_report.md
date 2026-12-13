# ECE260A - Lab 3

**Sanskriti Goyal (200231795) · Jeffrey Lee (200218585)**

**Contributions:** Sanskriti — DC comparison runs, results table, report figures. Jeffrey — transposed RTL, ModelSim, DC timing-closed run.

---

## Design 1) Ripple carry (reference) — `fir4rca_u.sv`

Provided starter. Input `a` goes through registers `ar, br, cr, dr`. Each cycle it adds the four taps with ripple-style / cascaded adds and registers the sum to `s`.

At **0.5 ns** DC (65 nm): slack **−180 ps** (violated). Area / power in the table below.

---

## Design 2) CSA + prefix (tried, not final)

We also tried a CSA tree + Sklansky / Kogge-Stone final adder (`fir4_proposed`, `dc_proposed0` / `dc_proposed1`).

Both still had slack **−180 ps** at 0.5 ns (better area than ref, but did **not** meet timing). So we did not submit these as the final design.

---

## Design 3) Transposed FIR (final proposed) — `fir4_transposed.sv`

Same ports / function as the reference. Partial sums are stored in registers so each path is only a **2-input** add:

- `U <= ar + br`
- `T <= ar + U`
- `s <= ar + T`

After reset everything is 0, so the output matches the reference cycle-by-cycle.

### Code ->

![fir4_transposed.sv](report_figs/code_transposed_editor.png)

### Simulation (ModelSim)

Starter TB `project_tb2_u` with DUT = transposed: `dif1` stays **0**. Self-check TB: **PASS: 5047 cycles, 0 mismatches**.

![ModelSim waveform — transposed on starter TB](report_figs/modelsim_transposed_wave.png)

![Starter TB project_tb2_u + fir4_transposed — diff all 0](report_figs/starter_tb_transposed.png)

![Self-check TB PASS — 5047 cycles, 0 mismatches](report_figs/sim_pass_modelsim.png)

### DC timing (0.5 ns) — MET

![report_timing slack MET](report_figs/timing_met.png)

### DC area

![report_area](report_figs/area.png)

---

## Comparison table (Design Compiler, 65 nm, 0.5 ns)

| Metrics | Ripple Carry (Reference) | Proposed (transposed) |
|---------|--------------------------|------------------------|
| Worst negative slack (setup), ps | −180 | **0 (MET)** |
| Total dynamic power | 1.8862 mW | 1.6991 mW |
| Leakage power | 28.8857 µW | 14.5316 µW |
| Area of combinational logic | 2103.84 | 1188.00 |
| # of combinational cells | 907 | 633 |
| Total area | 2745.00 | 1797.48 |

Tried but not final: CSA+Sklansky / CSA+KS also −180 ps (see `dc_proposed0`, `dc_proposed1`).

---

## What did not work / why we picked transposed

CSA + prefix cut area/power vs ref but still missed 0.5 ns. Transposed form met slack (**0.00**) and also improved area and power, so that is our single proposed design.

---

## Pointers (ieng6 server)

- Proposed SV: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_transposed/rtl/fir4_transposed.sv`
- Proposed reports: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_transposed/log/`
- Proposed netlist: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_transposed/fir4_transposed.out.v`
- Reference reports: `/home/linux/ieng6/students/949/s3goyal/lab3/run_dc_setup_reference/log/`
- Tried variants: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_proposed0/`, `.../dc_proposed1/`

Optional GitHub mirror: https://github.com/jxnlee/fir-filter-rtl
