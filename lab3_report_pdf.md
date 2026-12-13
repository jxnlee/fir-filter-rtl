# ECE260A - Lab 3

**Sanskriti Goyal (200231795) · Jeffrey Lee (200218585)**

**Contributions:**
- Sanskriti Goyal: Design Compiler runs / comparisons on ieng6, results table, report figures / PDF
- Jeffrey Lee: Proposed RTL (CSA+prefix and transposed), ModelSim, DC run that closed timing

---

## Design 1) Ripple carry (reference) — `fir4rca_u.sv`

This is the provided starter. The input `a` is clocked into a delay line `ar → br → cr → dr` so those four registers always hold the most recent samples. Each cycle the design adds the four taps (two parallel adds, then a final add) and registers the result on `s`.

Because a lot of that adding is still carry-heavy, the flop-to-flop path is long at a **0.5 ns** clock. On Design Compiler (65 nm) the reference has **Critical Path Slack = −180 ps** (setup violated). Power and area for this design are in the comparison table.

---

## Design 2) CSA + prefix adder (tried, not final)

Before settling on transposed form, we tried a **carry-save tree** plus a parallel-prefix final adder (`fir4_proposed`):

- CSA stages compress `ar+br+cr+dr` into two vectors without a long carry chain
- Final CPA: **Sklansky** (`dc_proposed0`) or **Kogge-Stone** (`dc_proposed1`)

Idea: shorter logic depth than cascaded ripple. In practice, at 0.5 ns both still reported **slack −180 ps**. They did beat the reference on area / cells / leakage, but they did **not** meet the clock, so we did not submit them as the final proposed design.

---

## Design 3) Transposed FIR (final proposed) — `fir4_transposed.sv`

**This is the design we submit.**

Same ports, same function, same latency as the reference: each cycle

`s = x[n-1] + x[n-2] + x[n-3] + x[n-4]`.

Instead of doing one big 4-operand combinational sum between the delay-line flops and `s`, we **build partial sums in registers** so every register-to-register path is only a **two-input** add:

- `U <= ar + br` (sum of 2 taps)
- `T <= ar + U` (sum of 3 taps)
- `s <= ar + T` (sum of 4 taps)

After reset, `br = U = T = 0`, same as a cleared delay line, so the output sequence matches the reference cycle-by-cycle. Each `+` is behavioral so DC / DesignWare can map a fast adder. That is why this version can **meet 0.5 ns** while the 4-tap combinational versions could not.

### Code ->

![code](report_figs/pdf/code_transposed_editor.png)

### Simulation (ModelSim)

We ran the course starter TB (`project_tb2_u`) with DUT = `fir4_transposed`: printed `diff` is **0** for all vectors. We also ran a self-checking TB that compares transposed (and other variants) to a golden model: **PASS: 5047 cycles checked, 0 mismatches**.

![wave](report_figs/pdf/modelsim_transposed_wave.png)

![starter](report_figs/pdf/starter_tb_transposed.png)

![pass](report_figs/pdf/sim_pass_modelsim.png)

### DC @ 0.5 ns (65 nm)

Transposed: **slack (MET) 0.00**. Critical path length ~0.47 ns (one 2-input add). Full path listing is in the timing report on the server (many endpoints; worst slack is 0.00).

![timing](report_figs/pdf/timing_met.png)

![area](report_figs/pdf/area.png)

---

## Comparison table (Design Compiler, 65 nm, 0.5 ns)

![Comparison table](report_figs/pdf/comparison_table.png)

For context: CSA+Sklansky / CSA+KS also had −180 ps slack (see `dc_proposed0`, `dc_proposed1`) — better area than ref, but still violated timing.

---

## What did not work / why we picked transposed

We expected CSA + prefix to improve WNS at 0.5 ns. It mainly helped **area and power**; slack stayed at −180 ps (same class as the reference). The reference’s final `+` can already be mapped to a fast DesignWare adder, so beating it on timing with another CPA style was hard.

Restructuring the datapath (transposed / pipelined partial sums) made each path a single 2-input add. That closed timing (**MET**) and still improved dynamic power, leakage, combinational area, and cell count vs the reference. So **transposed is our single proposed architecture**.

**Future ideas:** 4:2 compressors on a non-transposed path; buffered Sklansky / Han-Carlson; quantify register overhead vs throughput.

---

## Pointers (ieng6 server)

Graders: please use these **server** paths (GitHub optional).

- Proposed SV: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_transposed/rtl/fir4_transposed.sv`
- Proposed reports: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_transposed/log/` (`fir4_transposed_{timing,power,qor,area}.rpt`)
- Proposed netlist: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_transposed/fir4_transposed.out.v`
- Reference reports: `/home/linux/ieng6/students/949/s3goyal/lab3/run_dc_setup_reference/log/`
- Also tried: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_proposed0/`, `.../dc_proposed1/`

Optional mirror: `https://github.com/jxnlee/fir-filter-rtl`
