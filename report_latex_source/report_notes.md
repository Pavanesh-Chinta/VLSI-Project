# report_notes.md

## How the figures were made (2 Dec 2026)
- **Layouts:** I copied the .mag files to the scratchpad, rendered them with `magic -d XR` (WSLg) and `plot pnm`, and wrapped the result in a titled 300-dpi PNG (`scripts/render_all.sh`, `scripts/compose_layouts.py`). Labels come from the rlabel lines of each .mag. nor2 uses `Project\layout\part2\nor2_id.mag`, which has the name/roll label, as you asked. LVS was run on `nor2.mag`, and both are DRC-clean.
- **Floor plans:** drawn from the use/transform/box lines of the .mag files (`scripts/floorplan.py`, `evidence/instances.txt`).
- **ngspice:** I re-ran these decks from a scratch mirror of `Project\layout\sim_fix` with `timeout 120`, one at a time: dff_pex_nom/setup/hold and cla4_tb_step9_pex. The only change is a copy of each deck (`fig_*.cir`) with a `curplottitle` and `wrdata` line added before `.endc`. Every `.meas` value matched the original log exactly. The plot titles are `Chinta-Pavanesh-2025102080-Q<q>-Part<p>`.
- **Verilog:** I re-ran iverilog 12 / vvp, with results identical to the original logs. The only difference is that the `$finish` line numbers changed (58 to 64, 134 to 140) because the testbench now carries the ID module. The waveforms are rendered from the VCD by `scripts/vcd_plot.py`. Your old `plot_waveforms.py` hardcoded the bus values, so its PNGs were not used.
- **Photos:** byte-identical copies, checked with MD5. They are JPEG, not PNG, to avoid recompression.

## Failures (rule 5: 3 strikes)
| Run | Attempts | Error | Hypothesis |
|---|---|---|---|
| cla4_tb_step6_pex.cir | 1 | timeout 124 at 120 s | needs about 324 s (original log "Total elapsed time") |
| tb_cla8_step3_modes.cir | 1 | timeout 124 | needs about 476 s |
| tb_cla8_step4a_delay.cir | 1 | timeout 124 | needs about 244 s |
| GTKWave screen grab | 2 | PIL `X get_image failed`; Print_To_File needs ps2pdf | WSLg XWayland does not allow root-window capture |
| Magic `plot pnm` with `-dnull` | 1 | blank image | no display styles loaded without a display, so I used `-d XR` instead |

## Recomputed values that differ from the notes (not changed in the report without your OK)
1. **Table A, post-layout "handout vector" formula clock:** the notes use 793.5 ps, which gives 1260.2 MHz. `cla4_tb_step9_pex.log` holds two measurement blocks: the first gives tpHL,S3 = 792.32 ps (1262.1 MHz), the second gives 793.51 ps. The report uses 792.3 ps in Table V and does not quote the 1260 MHz figure.
2. **cla4_reg height:** the notes say 550 lambda, but Magic's bounding box is 544 lambda (`render.log`). The report uses 544.
3. **carry4 / sumbit device counts:** final_report.md lists 82 and 6, but comp_carry4.out and comp_sumbit.out say 92 and 8. The report uses 92 and 8.
4. **Part II basis:** the delay penalty uses the S7 rise edge (handout), while PDP/EDP use each circuit's worst S7 edge (fall: 1334.3 / 1419.3 ps), as the logs do. On the rise basis, the EDP penalty would be +10.9 % instead of +16.3 %. This is flagged in a table footnote.

## Known issues 1 to 5 (how I applied them)
1. **Table B tpd basis:** both columns already use the same definition, the max over both C0 edges (handout step 9): 607.8 ps sch (C0 rise) and 827.3 ps PEX (C0 fall). The report uses this and says so. Other bases (C0 rise only, or the all-vectors max with 665.8 ps sch) are in `recompute.py` output. **Your decision is pending.**
2. **Part II Mode 0 schematic:** 949.13 ps is `tpd_simd_s7_rise` (used by 38.68 / 910.45 = 4.25 %). 959.45 ps is `tpd_simd_s7_fall` / `tpd_simd_max`. The report uses 949.13.
3. **Formula vs 0-error clock:** explained in two sentences in Q10.
4. **Setup/hold:** only the measured values, with one sentence on the replaced 60 ps estimate.
5. **Power:** worded as a hypothesis.

## Figure checklist (placeholders and expected paths)
| Placeholder | Expected path |
|---|---|
| Q6 cla4_reg functional (PEX) | Final Submission\Figures\part1\P1_Q6_cla4_reg_functional_pex.png |
| Part II S7 delay base vs SIMD | Final Submission\Figures\part2\P2_Q4a_delay_base_vs_simd_pex.png |
| Part II mode 0 vs mode 1 | Final Submission\Figures\part2\P2_Q3_modes_pex.png |
| Vivado utilization | Final Submission\Figures\part3\P3_vivado_utilization.png |
| Vivado timing | Final Submission\Figures\part3\P3_vivado_timing.png |
| Vivado schematic | Final Submission\Figures\part3\P3_vivado_schematic.png |
| FPGA board, cla4 | Final Submission\Figures\part3\P3_fpga_board_cla4.png |
| FPGA board, cla8 | Final Submission\Figures\part3\P3_fpga_board_cla8.png |

Drop a PNG at the path and recompile (run `pdflatex report.tex` twice in `01_Report_PDF\src`). The box is replaced automatically.

## Update (2 Dec, afternoon): real tool-window screenshots
- Magic, GTKWave and ngspice windows were opened in WSLg and captured with `scripts/capwin.ps1` (Windows screen copy of that window only), one program at a time. Three captures that caught a WhatsApp pop-up were retaken.
- `*_crop.png` files keep the Magic/GTKWave title and menu bar and drop empty canvas rows (pixels copied unchanged, `scripts/crop_magic.py`, `crop_gtk.py`).
- Re-run measurements (gui_*.log) match the original logs: step6 errtot 2.97025e-10 / pavg 1.59951e-3; step4a 1301.239 / 1351.846 ps; step3 1416.97 / 824.615 ps; pgbit/sumbit/carry4/nor2 errtot identical.
- Your 15-Nov screenshots in `06_Screenshots` predate the name/roll text on dff/cla4_core/cla4_reg (geometry otherwise identical); the report uses the new captures.
