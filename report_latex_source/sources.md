# sources.md: every number in report.tex and the file it comes from

FS = `Final Submission\`, P = `Project\` (read only). "Re-run" = I re-ran the deck on 2 Dec 2026 and the value matched the original log exactly (evidence in `src\evidence\`).

| Number in report | Value | Source file (measurement name) |
|---|---|---|
| Device counts inv..cla8_simd | 2,4,6,8,6,2,4,18,8,20,92,202,490(=20x14+202+...),4,404,408 | FS\02...\layout\comp_*.out, FS\03...\layout\comp_*.out ("Number of devices", "Circuits match uniquely") |
| cla4_reg = 490 T | 490 | 14 dff x 20 + 202 + 4 loadinv x 2 = 490 (cells.sp hierarchy; comp_cla4_reg.out sub-blocks 20/202/2) |
| Widths (Wn/Wp) | see Table I | FS\05_Reference_Models\cells.sp |
| Cell sizes W x H (lambda) | 40x104 ... 9188x544, 6408x354, 6504x364 | src\evidence\render.log (Magic `box values` after `select top cell`) |
| Pitches 104/416/456/468/60/78/96/80/1212/3204 | | src\evidence\instances.txt (use/transform/box parsed from .mag) |
| DRC = 0 for all 18 cells | 0 | src\evidence\drc_results.log (Magic `drc listall count total`, run 2 Dec) |
| pgbit errtot | 3.17554e-4 / 3.10874e-4 V | P\verify\tb_pgbit.log / P\layout\sim\tb_pgbit.log |
| sumbit errtot | 2.05990e-7 / 1.78467e-7 V | P\verify\tb_sumbit.log / P\layout\sim\tb_sumbit.log |
| carry4 errtot | 6.17820e-3 / 5.94987e-3 V | P\verify\tb_carry4.log / P\layout\sim\tb_carry4.log |
| cla4_core maxerr, 512 vectors | 0 / 3.100098e-11 V | P\verify\tb_core_exhaustive.log / P\layout\sim\tb_core_exhaustive.log |
| nor2 errtot, tpd | 2.59193e-4 / 2.55490e-4 V; 64.29 / 69.26 ps | P\layout\part2\sim\tb_nor2.log / P\layout\part2\sim_post\tb_nor2.log (tpd_nor2_max) |
| DFF tcq_lh / tcq_hl sch | 185.18 / 184.45 ps | FS\02...\sim_final\dff_schematic_nom.log |
| DFF tcq_lh / tcq_hl PEX | 295.89 / 242.35 ps | dff_pex_nom.log (re-run) |
| setup sch / PEX | -9 / +2 ps | dff_schematic_setup.log (dsu), dff_pex_setup.log (dsu, re-run) |
| hold sch / PEX | +8 / -2 ps | dff_schematic_hold.log (dho), dff_pex_hold.log (dho, re-run) |
| tcq at limits | 203.25, 203.67 / 324.91, 319.80 ps | the same four logs (tcq_lh) |
| Q6 errtot (20 vectors, 4 ns) | 0 / 2.97025e-10 V | P\layout\sim_fix\cla4_tb_step6_sch.log / FS\02...\sim_final\cla4_tb_step6_pex.log; 20 = count of `.meas e<k>` in the deck |
| Q6 Pavg at 4 ns | 1.07537 / 1.59951 mW | same two logs (pavg) |
| C0 rise S3 fall | 607.79 / 792.32 ps | cla4_tb_step9_sch.log / cla4_tb_step9_pex.log (tphl_s3, first .meas block; re-run) |
| C0 fall S3 rise | 589.12 / 827.30 ps | same (tplh_s3) |
| C0 rise C4 rise PEX | 485.31 ps | cla4_tb_step9_pex.log (tplh_c4) |
| tpd_max | 607.8 / 827.3 ps | same (tpd_max) |
| B0 vector C4 fall | 665.80 / 755.59 ps | P\layout\sim\cla4_tb_step9_b0_sch.log / FS\02...\sim_postlayout_blocks\cla4_tb_step9_b0_pex.log (tphl_c4, tpd_max) |
| Formula fmax | 1648.0 / 1208.8 MHz | arithmetic: 1/(607.8-9+8), 1/(827.3+2-2) (recompute.py) |
| Formula run fails, errtot 122 | 122 | cla4_pex_formula_fmax_slowest.log (errtot) |
| 0-error clocks 0.980 / 1.460 ns | 1020.4 / 684.9 MHz | cla4_sch_pass_0.980n.log, cla4_pex_pass_1.460n.log (errtot 0 / 2.97e-10); `.param Tclk` in the .cir |
| Pavg own clock | 4.47241 / 4.46912 mW | same two logs (pavg) |
| PDP / EDP own clock | 2.71833 / 3.69730 pJ; 1.65220 / 3.05878 zJs | same (pdp, edp); recomputed, match |
| Pavg / PDP at common 1.460 ns | 2.94342 mW / 1.78901 pJ (sch) | cla4_sch_pass_1.460n.log |
| Deltas +36.1, +36.0, +85.1, +51.8, +106.7, +48.7, -32.9 % | | recompute.py |
| Part II tpd base / simd, Cin rise to S7 | 1301.24 / 1351.85 ps (PEX); 910.45 / 949.13 ps (sch) | FS\03...\sim_postlayout\tb_cla8_step4a_delay.log / sim_schematic\... (tpd_*_s7_rise) |
| Part II Cin fall to S7 | 1334.33 / 1419.32 ps | same (tpd_*_s7_fall) |
| Delay penalty | +50.61 ps, +3.89 % (PEX); +38.68 ps, +4.25 % (sch) | same (delta_tpd_rise_ps, pct_delay_rise); recomputed, match |
| Mode 0 worst (B0 vector) / Cin vector | 1675.85 / 1416.97 ps | sim_postlayout\tb_cla8_step3_modes.log (tpd_mode0_b0, tpd_mode0_cin) |
| Mode 1 CLA0 / CLA1 | 824.61 / 761.79 ps | same (tpd_mode1_cla0, tpd_mode1_cla1) |
| Mode 1 S7 isolation | 1.800 V min | same (m1_s7_iso_min) |
| Pavg base / m0 / m1 | 1.96661 / 2.02150 / 1.59773 mW | tb_cla8_step4b_base_settled.log, _power_settled.log, _simd1_settled.log (post-layout) |
| PDP base / m0 / m1 | 2.62411 / 2.86916 / 1.31750 pJ | same logs |
| EDP base / m0 / m1 | 3.50142 / 4.07226 / 1.08643 zJs | same logs |
| Power penalty +2.79 %, m1 -18.8 %, EDP +16.3 % | | recompute.py |
| Power Tclk 1.730 ns | (20.7602-3.46)/10 | iavg window `from= 3.46e-09 to= 2.07602e-08` in the step4b logs |
| Yosys cla4 6 LUTs; cla8_simd 17 LUTs, 28 FDRE | | FS\04...\synthesis_yosys\cla4_synth.log, cla8_simd_synth.log (statistics) |
| Post-synthesis PASS | | tb4_synth.log, tb8_synth.log |
| tb_cla4 512 vectors, 0 errors; tb_cla8 262,144 + 2,010, 0 errors | | src\evidence\tb_cla4_rerun.log, tb_cla8_rerun.log (re-run; match FS\04...\sim\*.log) |
| Scope 10.0 V/div, 1 us/div, Freq(1) 390.6 kHz, Pk-Pk 33.8 / 34.6 V | | read from the photos Oscilloscope 1.jpeg / 4.jpeg |
| Scope pins T6 / T5 | | FS\04...\fpga\boolean_manual.xdc (servo[0], servo[1]) |
