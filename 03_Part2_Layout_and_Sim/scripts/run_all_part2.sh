#!/bin/bash
# Reproduce Part 2 layout generation, DRC, extraction, LVS, and post-layout simulations.
# Usage:
#   ./run_all_part2.sh             # Full flow (layout + DRC + PEX/LVS + post-layout sims)
#   ./run_all_part2.sh --sim-only  # Clean and re-run only post-layout simulations (leaves frozen layouts untouched)
set -e
cd "$(dirname "$0")" || exit 1

SIM_ONLY=0
if [ "${1:-}" = "--sim-only" ]; then
  SIM_ONLY=1
fi

if [ "$SIM_ONLY" -eq 0 ]; then
  echo "============================================================"
  echo " [1/2] Layout Generation, DRC, Extraction, and Netgen LVS"
  echo "============================================================"

  echo "--- nor2 ---"
  timeout 120 magic -dnull -noconsole -rcfile .magicrc -T ../SCN6M_DEEP.09.tech27 gen_nor2.tcl > gen_nor2.log 2>&1
  grep -E "DRC_ERRORS|EXTRACTION" gen_nor2.log
  tail -n 30 gen_nor2.log
  timeout 120 netgen -batch eval "lvs [list ../../cells.sp nor2] [list nor2_lvs.spice nor2] setup_part2.tcl comp_nor2.out" > lvs_nor2_run.log 2>&1
  grep -E "match|property|Number of" comp_nor2.out
  tail -n 30 comp_nor2.out

  echo "--- cla8_base ---"
  timeout 60 python3 build_cla8_base.py --groups all --extract -o gen_cla8_base.tcl
  timeout 120 magic -dnull -noconsole -rcfile .magicrc -T ../SCN6M_DEEP.09.tech27 gen_cla8_base.tcl > gen_cla8_base.log 2>&1
  grep -E "BBOX_LAMBDA|DRC_ERRORS|LVS_EXTRACTION" gen_cla8_base.log
  tail -n 30 gen_cla8_base.log
  timeout 60 python3 build_cla8_base.py --groups none --no-drc --extract-pex -o extract_cla8_base_pex.tcl
  timeout 120 magic -dnull -noconsole -rcfile .magicrc -T ../SCN6M_DEEP.09.tech27 extract_cla8_base_pex.tcl > extract_cla8_base_pex.log 2>&1
  grep -E "PEX_EXTRACTION" extract_cla8_base_pex.log
  tail -n 30 extract_cla8_base_pex.log
  timeout 120 netgen -batch eval "lvs [list ../../cells.sp cla8_base] [list cla8_base_lvs.spice cla8_base] setup_part2.tcl comp_cla8_base.out" > lvs_cla8_base_run.log 2>&1
  grep -E "match|Number of" comp_cla8_base.out
  tail -n 30 comp_cla8_base.out
  timeout 60 python3 render_part2_png.py cla8_base cla8_base.png
  timeout 60 python3 -c "import sys, render_part2_png as r; rects = r.parse_mag('cla8_base', ['.', '..']); r.render_png(rects, 'cla8_base_zoom.png', scale=4.0, bbox=(80, 320, 430, 360), margin=10)"

  echo "--- cla8_simd ---"
  timeout 60 python3 build_cla8_simd.py --groups all --extract -o gen_cla8_simd.tcl
  timeout 120 magic -dnull -noconsole -rcfile .magicrc -T ../SCN6M_DEEP.09.tech27 gen_cla8_simd.tcl > gen_cla8_simd.log 2>&1
  grep -E "BBOX_LAMBDA|DRC_ERRORS|LVS_EXTRACTION" gen_cla8_simd.log
  tail -n 30 gen_cla8_simd.log
  timeout 60 python3 build_cla8_simd.py --groups none --no-drc --extract-pex -o extract_cla8_simd_pex.tcl
  timeout 120 magic -dnull -noconsole -rcfile .magicrc -T ../SCN6M_DEEP.09.tech27 extract_cla8_simd_pex.tcl > extract_cla8_simd_pex.log 2>&1
  grep -E "PEX_EXTRACTION" extract_cla8_simd_pex.log
  tail -n 30 extract_cla8_simd_pex.log
  timeout 120 netgen -batch eval "lvs [list ../../cells.sp cla8_simd] [list cla8_simd_lvs.spice cla8_simd] setup_part2.tcl comp_cla8_simd.out" > lvs_cla8_simd_run.log 2>&1
  grep -E "match|property|Number of" comp_cla8_simd.out
  tail -n 30 comp_cla8_simd.out
  timeout 120 bash run_cla8_simd_wl_lvs.sh > /dev/null
  tail -n 30 lvs_cla8_simd_wl.log
  timeout 60 python3 render_part2_png.py cla8_simd cla8_simd.png
  timeout 60 python3 -c "import sys, render_part2_png as r; rects = r.parse_mag('cla8_simd', ['.', '..']); r.render_png(rects, 'cla8_simd_zoom.png', scale=4.0, bbox=(80, 320, 430, 370), margin=10)"
  timeout 60 python3 -c "import sys, render_part2_png as r; rects = r.parse_mag('nor2_id', ['.', '..']); r.render_png(rects, 'nor2.png', scale=3.0); r.render_png(rects, 'nor2_zoom.png', scale=5.0, bbox=(-120, 100, 220, 140), margin=10)"
else
  echo "============================================================"
  echo " [1/2] Skipping layout regeneration (--sim-only mode)"
  echo "============================================================"
fi

echo "============================================================"
echo " [2/2] Clean Post-Layout NGSPICE Simulations (sim_post/)"
echo " Running ONE AT A TIME (timeout 600)"
echo "============================================================"
cd sim_post || exit 1
rm -f ./*.log temp_*.cir

echo "--- [1/13] tb_nor2 ---"
timeout 600 ngspice -b -o tb_nor2.log tb_nor2.cir > /dev/null 2>&1

echo "--- [2/13] DFF PEX setup/hold bisection ---"
timeout 120 python3 measure_dff_pex_part2.py
rm -f temp_dff_pex_run.cir

echo "--- [3/13] tb_cla8_func ---"
timeout 600 ngspice -b -o tb_cla8_func.log tb_cla8_func.cir > /dev/null 2>&1

echo "--- [4/13] tb_cla8_step3_modes ---"
timeout 600 ngspice -b -o tb_cla8_step3_modes.log tb_cla8_step3_modes.cir > /dev/null 2>&1

echo "--- [5/13] tb_cla8_step4a_delay ---"
timeout 600 ngspice -b -o tb_cla8_step4a_delay.log tb_cla8_step4a_delay.cir > /dev/null 2>&1

echo "--- [6/13] tb_cla8_step4b_power (704.56 MHz) ---"
timeout 600 ngspice -b -o tb_cla8_step4b_power.log tb_cla8_step4b_power.cir > /dev/null 2>&1

echo "--- [7/13] tb_cla8_step4b_base (704.56 MHz) ---"
timeout 600 ngspice -b -o tb_cla8_step4b_base.log tb_cla8_step4b_base.cir > /dev/null 2>&1

echo "--- [8/13] tb_cla8_step4b_simd1 (704.56 MHz) ---"
timeout 600 ngspice -b -o tb_cla8_step4b_simd1.log tb_cla8_step4b_simd1.cir > /dev/null 2>&1

echo "--- [9/13] tb_cla8_step4b_settle ---"
timeout 600 ngspice -b -o tb_cla8_step4b_settle.log tb_cla8_step4b_settle.cir > /dev/null 2>&1

echo "--- [10/13] tb_cla8_step4b_power_settled (578.03 MHz) ---"
timeout 600 ngspice -b -o tb_cla8_step4b_power_settled.log tb_cla8_step4b_power_settled.cir > /dev/null 2>&1

echo "--- [11/13] tb_cla8_step4b_base_settled (578.03 MHz) ---"
timeout 600 ngspice -b -o tb_cla8_step4b_base_settled.log tb_cla8_step4b_base_settled.cir > /dev/null 2>&1

echo "--- [12/13] tb_cla8_step4b_simd1_settled (578.03 MHz) ---"
timeout 600 ngspice -b -o tb_cla8_step4b_simd1_settled.log tb_cla8_step4b_simd1_settled.cir > /dev/null 2>&1

echo "--- [13/13] tb_cla8_step4b_settle_1730p ---"
timeout 600 ngspice -b -o tb_cla8_step4b_settle_1730p.log tb_cla8_step4b_settle_1730p.cir > /dev/null 2>&1

echo "============================================================"
echo " Log Tails (last 30 lines) & Summary Lines"
echo "============================================================"
for log in tb_nor2.log tb_cla8_func.log tb_cla8_step3_modes.log tb_cla8_step4a_delay.log tb_cla8_step4b_power.log tb_cla8_step4b_base.log tb_cla8_step4b_simd1.log tb_cla8_step4b_settle.log tb_cla8_step4b_power_settled.log tb_cla8_step4b_base_settled.log tb_cla8_step4b_simd1_settled.log tb_cla8_step4b_settle_1730p.log; do
  echo ">>> $log (summary + tail 30) <<<"
  grep -iE "errtot|maxerr|maxrail|tpd_|delta_tpd|pct_delay|pavg|pdp|edp|m1_s7_iso" "$log" | head -n 25
  tail -n 30 "$log"
done

timeout 60 python3 print_part2_tables.py

echo "============================================================"
echo " [3/3] Fixed Frequency Power Suite (sim_fix/)"
echo "============================================================"
bash ../run_fix_part2.sh

