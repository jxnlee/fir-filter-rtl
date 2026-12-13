# ECE 260A Lab 3: 4-tap 16-bit unsigned averaging FIR filter

**Team:** Sanskriti Goyal (200231795) · Jeffrey Lee (200218585)

**Contributions:**
- Sanskriti Goyal: Design Compiler setup on ieng6, CSA/prefix comparison runs, results table, report polish
- Jeffrey Lee: Proposed RTL (CSA + prefix; transposed form), ModelSim simulation, DC runs that closed timing

*(Only one partner submits this report to Canvas.)*

---

## 1. Reference design (ripple carry)

The reference (`fir4rca_u`) adds `ar + br` and `cr + dr` with two 16-bit ripple-carry adders in parallel, then a final add of those partial sums. Cascaded carry chains make the flop-to-flop path long at a **0.5 ns** clock, so DC pushes low-Vt / high-drive cells and still reports negative slack.

## 2. Final proposed architecture: transposed-form FIR

**Submitted design:** `fir4_transposed` (`src/fir4_transposed.sv`).

Same function, ports, input register, and output register as the reference: each cycle

\[
s = x[n{-}1] + x[n{-}2] + x[n{-}3] + x[n{-}4].
\]

**Idea.** Instead of summing four registered taps in one big combinational cloud, build partial sums **ahead of time** in registers so every register-to-register path is only a **two-operand** add:

```
  a → [ar] → [br]
         │      │
         └──+───┘
            │
           [U] = ar + br          (2 taps, w+1 bits)
            │
           [T] = ar + U           (3 taps, w+2 bits)
            │
           [s] = ar + T           (4 taps, w+2 bits)
```

After reset, `br = U = T = 0`, matching an all-zero delay line, so the output sequence matches the reference cycle-for-cycle. Each `+` is behavioral so DesignWare can map a fast adder. Flop count is 85 vs 82 in the reference (extra bits in `U`/`T`).

**Why this meets 0.5 ns.** The critical path is one 2-input add (~0.47 ns arrival) instead of a 4-operand tree / wide CPA after two CSA stages.

## 3. Architectures tried (not the final submission)

| Design | Idea | DC @ 0.5 ns |
|--------|------|-------------|
| CSA + Sklansky (`dc_proposed0`) | CSA tree + prefix CPA | Slack **−180 ps**; area/power better than ref |
| CSA + Kogge-Stone (`dc_proposed1`) | Same CSA, denser prefix | Slack **−180 ps**; even smaller than Sklansky |
| CSA + behavioral final `+` | Let DW map the CPA | Still ~−180…−190 ps |

These improve PPA vs the reference but **do not close timing**. We keep them as exploration; the **transposed** form is the single proposed design.

## 4. Verification (ModelSim)

Transcript: `simulation/transcript` (pushed with simulation results).

**1. Self-checking TB** (`tb/tb_fir4_proposed.sv`) — compares Sklansky, Kogge-Stone, reference, and **transposed** to a golden model every cycle:

```
# PASS: 5047 cycles checked, 0 mismatches
```

(Appears twice in the transcript after `run -all` on `work.tb_fir4_proposed`.)

**2. Course starter TB** (`tb/project_tb2_u.sv`) with DUT = `fir4_transposed` — 25 random vectors; printed `diff` column all `00000` (matches golden `s_b`):

```
# a   s  s_b  diff
# 3524    00000   00000   00000
# 5e81    03524   03524   00000
# ...
# 7ae8    2b261   2b261   00000
```

**Bit-level model** (earlier CSA + prefix bring-up): 0 mismatches on 400,008 comparisons.

## 5. Synthesis results (Design Compiler, 65 nm, 0.5 ns)

Tool: DC Q-2019.12 · TSMC 65 nm · clock **0.5 ns**.

| Metric | Ripple carry (Reference) | Proposed (transposed) |
|--------|--------------------------|------------------------|
| Worst negative slack, setup (ps) | −180 | **0 (MET)** |
| Total dynamic power | 1.8862 mW | 1.6991 mW (**−9.9%**) |
| Leakage power | 28.8857 µW | 14.5316 µW (**−49.7%**) |
| Area of combinational logic | 2103.84 | 1188.00 (**−43.5%**) |
| # of combinational cells | 907 | 633 (**−30.2%**) |
| Total area | 2745.00 | 1797.48 (**−34.5%**) |

For context (same clock, both still violated): Sklansky total area 2209 / −180 ps; Kogge-Stone 1989 / −180 ps.

**Server pointers (ieng6 / repo DC trees)**
- Proposed RTL: `dc_transposed/rtl/fir4_transposed.sv` (also `src/fir4_transposed.sv`)
- Proposed reports: `dc_transposed/log/fir4_transposed_{power,timing,qor,area}.rpt`
- Reference: `run_dc_setup_reference/log/fir4rca_u_*.rpt`
- Tried variants: `dc_proposed0/`, `dc_proposed1/`

## 6. Discussion

- **Timing closed** because each path is a single 2-input add, not a 4-tap combinational sum.
- **PPA also improved** vs reference (area, cells, dynamic, leakage) while meeting slack.
- **What did not work as expected:** CSA + prefix alone did not buy positive slack at 0.5 ns (DC already maps the reference’s final `+` aggressively). Restructuring the datapath (transposed / pipelined partial sums) was what met the clock.
- **Future work:** Han-Carlson / buffered Sklansky on a non-transposed path; 4:2 compressors; quantify register overhead vs throughput.

## 7. Conclusion

We submit the **transposed-form** FIR as the final proposed design. It matches the reference I/O behavior, **meets 0.5 ns** (slack 0.00), and improves power and area versus the ripple-carry reference. CSA + Sklansky/KS were evaluated and documented but not selected because they still violated timing.
