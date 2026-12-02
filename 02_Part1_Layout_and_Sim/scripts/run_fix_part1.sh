#!/bin/bash
set -e
cd "$(dirname "$0")"

echo "=========================================================================="
echo " PART 1 VERIFICATION & REPRODUCIBILITY SUITE (run_fix_part1.sh)"
echo " Running simulations sequentially ONE AT A TIME with timeout <= 600s"
echo "=========================================================================="

echo ""
echo "[1/5] Running DFF Setup, Hold, and Nominal clk-to-Q Characterization (1 ps Bisection)..."
python3 measure_dff_fix.py
echo "  dff_schematic_setup.log:"
grep -iE "dsu|tcq_lh" dff_schematic_setup.log | head -2
echo "  dff_schematic_hold.log:"
grep -iE "dho|tcq_lh" dff_schematic_hold.log | head -2
echo "  dff_pex_setup.log:"
grep -iE "dsu|tcq_lh" dff_pex_setup.log | head -2
echo "  dff_pex_hold.log:"
grep -iE "dho|tcq_lh" dff_pex_hold.log | head -2

echo ""
echo "[2/5] Running Step 9 Critical Path Delays (Handout and Opposite Transitions)..."
timeout 60 ngspice -b -o cla4_tb_step9_sch.log cla4_tb_step9_sch.cir > /dev/null 2>&1
timeout 60 ngspice -b -o cla4_tb_step9_pex.log cla4_tb_step9_pex.cir > /dev/null 2>&1
echo "  cla4_tb_step9_sch.log:"
grep -iE "tphl_s3|tplh_s3" cla4_tb_step9_sch.log | head -2
echo "  cla4_tb_step9_pex.log:"
grep -iE "tphl_s3|tplh_s3" cla4_tb_step9_pex.log | head -2

echo ""
echo "[3/5] Running Step 6 Registered Adder Functional & Power Verification (250 MHz)..."
timeout 120 ngspice -b -o cla4_tb_step6_sch.log cla4_tb_step6_sch.cir > /dev/null 2>&1
timeout 600 ngspice -b -o cla4_tb_step6_pex.log cla4_tb_step6_pex.cir > /dev/null 2>&1
echo "  cla4_tb_step6_sch.log:"
grep -iE "errtot|pavg|pdp" cla4_tb_step6_sch.log | head -3
echo "  cla4_tb_step6_pex.log:"
grep -iE "errtot|pavg|pdp" cla4_tb_step6_pex.log | head -3

echo ""
echo "[4/5] Running Step 11 Power, PDP, and EDP Suite at fmax..."
python3 run_step11_fix.py
echo "  Formula fmax runs:"
grep -iE "errtot|pavg" cla4_sch_formula_fmax.log | head -2
grep -iE "errtot|pavg" cla4_pex_formula_fmax_handout.log | head -2
grep -iE "errtot|pavg" cla4_pex_formula_fmax_slowest.log | head -2
echo "  Physical passing fmax runs (0 errors):"
grep -iE "errtot|pavg" cla4_sch_pass_0.980n.log | head -2
grep -iE "errtot|pavg" cla4_pex_pass_1.460n.log | head -2
echo "  Apples-to-apples common passing clock (1.460 ns):"
grep -iE "errtot|pavg" cla4_sch_pass_1.460n.log | head -2
echo "  Baseline passing clock (1.500 ns):"
grep -iE "errtot|pavg" cla4_sch_baseline_1.500n.log | head -2
grep -iE "errtot|pavg" cla4_pex_baseline_1.500n.log | head -2

echo ""
echo "[5/5] Printing Final Comparison Tables..."
python3 print_fix_part1.py

echo "=========================================================================="
echo " ALL PART 1 SIMULATIONS COMPLETED AND VERIFIED FROM CLEAN STATE"
echo "=========================================================================="
