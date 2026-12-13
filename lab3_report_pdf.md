# ECE260A - Lab 3

**Sanskriti Goyal (200231795) · Jeffrey Lee (200218585)**

**Contributions:** Sanskriti — DC comparison runs, results table, report figures. Jeffrey — transposed RTL, ModelSim, DC timing-closed run.

---

## Design 1) Ripple carry (reference) — `fir4rca_u.sv`

Provided starter. Input `a` through `ar, br, cr, dr`; sum registered to `s`. At **0.5 ns** DC (65 nm): slack **−180 ps**.

## Design 2) CSA + prefix (tried, not final)

CSA tree + Sklansky / Kogge-Stone (`dc_proposed0` / `dc_proposed1`): still **−180 ps** at 0.5 ns (better area than ref, did not meet timing). Not submitted as final.

## Design 3) Transposed FIR (final proposed) — `fir4_transposed.sv`

Same ports/function as reference. Partial sums in registers so each path is a 2-input add: `U<=ar+br`, `T<=ar+U`, `s<=ar+T`. Matches reference cycle-by-cycle after reset.

### Code ->

![code](report_figs/pdf/code_transposed_editor.png)

### Simulation (ModelSim)

Starter TB + transposed: `diff` all 0. Self-check: **PASS: 5047 cycles, 0 mismatches**.

![wave](report_figs/pdf/modelsim_transposed_wave.png)

![starter](report_figs/pdf/starter_tb_transposed.png)

![pass](report_figs/pdf/sim_pass_modelsim.png)

### DC @ 0.5 ns

Timing **MET** (slack 0.00). Full paths: `dc_transposed/log/fir4_transposed_timing.rpt` / `*_qor.rpt`.

![timing](report_figs/pdf/timing_met.png)

![area](report_figs/pdf/area.png)

## Comparison table (DC, 65 nm, 0.5 ns)

![Comparison table](report_figs/pdf/comparison_table.png)


## Why transposed

CSA+prefix improved area/power but missed 0.5 ns. Transposed met slack and improved PPA → single proposed design.

## Pointers (ieng6 server)

Graders: please use these **server** paths (not required to use GitHub).

- Proposed SV: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_transposed/rtl/fir4_transposed.sv`
- Proposed reports: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_transposed/log/` (`fir4_transposed_{timing,power,qor,area}.rpt`)
- Proposed netlist: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_transposed/fir4_transposed.out.v`
- Reference reports: `/home/linux/ieng6/students/949/s3goyal/lab3/run_dc_setup_reference/log/`
- Also tried: `/home/linux/ieng6/students/949/s3goyal/lab3/dc_proposed0/`, `.../dc_proposed1/`

Optional mirror: `https://github.com/jxnlee/fir-filter-rtl` (same `dc_transposed/` tree in repo).
