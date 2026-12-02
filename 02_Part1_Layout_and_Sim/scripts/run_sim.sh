#!/bin/bash
set -e
cd "$(dirname "$0")"

echo "=========================================================="
echo " Post-Layout Characterization & Verification Suite"
echo "=========================================================="

echo "[1/11] Running Block-Level Verifications (pgbit, sumbit, carry4)..."
timeout 60 ngspice -b -o tb_pgbit.log tb_pgbit.cir > /dev/null 2>&1
timeout 60 ngspice -b -o tb_sumbit.log tb_sumbit.cir > /dev/null 2>&1
timeout 60 ngspice -b -o tb_carry4.log tb_carry4.cir > /dev/null 2>&1
grep -iE "errtot" tb_pgbit.log | head -1
grep -iE "errtot" tb_sumbit.log | head -1
grep -iE "errtot" tb_carry4.log | head -1

echo "[2/11] Running Exhaustive Core Functional Check (512 vectors)..."
timeout 300 ngspice -b -o tb_core_exhaustive.log tb_core_exhaustive.cir > /dev/null 2>&1
grep -iE "maxerr" tb_core_exhaustive.log | head -1

echo "[3/11] Running DFF Step 4 Nominal clk-to-Q Characterization..."
timeout 60 ngspice -b -o dff_tb_step4.log dff_tb_step4.cir > /dev/null 2>&1
grep -iE "tcq_lh|tcq_hl" dff_tb_step4.log | head -2

echo "[4/11] Running DFF Setup and Hold 1 ps Bisection Characterization..."
timeout 120 python3 measure_dff_setup_hold.py > /dev/null 2>&1
grep -iE "dsu" dff_schematic_setup.log | head -1
grep -iE "dsu" dff_pex_setup.log | head -1
grep -iE "dho" dff_schematic_hold.log | head -1
grep -iE "dho" dff_pex_hold.log | head -1

echo "[5/11] Running DFF tcq Physical Component Breakdown Experiments..."
python3 setup_experiments.py > /dev/null 2>&1
timeout 60 ngspice -b -o dff_tb_tcq_no_clk_caps.log dff_tb_tcq_no_clk_caps.cir > /dev/null 2>&1
timeout 60 ngspice -b -o dff_tb_tcq_no_junc.log dff_tb_tcq_no_junc.cir > /dev/null 2>&1
timeout 60 ngspice -b -o dff_tb_tcq_no_clk_no_junc.log dff_tb_tcq_no_clk_no_junc.cir > /dev/null 2>&1
grep -iE "tcq_lh" dff_tb_tcq_no_clk_caps.log | head -1
grep -iE "tcq_lh" dff_tb_tcq_no_junc.log | head -1
grep -iE "tcq_lh" dff_tb_tcq_no_clk_no_junc.log | head -1

echo "[6/11] Running Step 9 Critical Path Delay (C0 and B0 Vectors)..."
timeout 60 ngspice -b -o cla4_tb_step9.log cla4_tb_step9.cir > /dev/null 2>&1
timeout 60 ngspice -b -o cla4_tb_step9_b0_sch.log cla4_tb_step9_b0_sch.cir > /dev/null 2>&1
timeout 60 ngspice -b -o cla4_tb_step9_b0_pex.log cla4_tb_step9_b0_pex.cir > /dev/null 2>&1
grep -iE "tphl_s3|tplh_s3" cla4_tb_step9.log | head -2
grep -iE "tpd_max" cla4_tb_step9_b0_sch.log | head -1
grep -iE "tpd_max" cla4_tb_step9_b0_pex.log | head -1

echo "[7/11] Running Step 6 Registered Adder Verification (250 MHz)..."
timeout 120 ngspice -b -o cla4_tb_step6_correct_pdp_sch.log cla4_tb_step6_correct_pdp_sch.cir > /dev/null 2>&1
timeout 600 ngspice -b -o cla4_tb_step6_correct_pdp_pex.log cla4_tb_step6_correct_pdp_pex.cir > /dev/null 2>&1
timeout 600 ngspice -b -o cla4_tb_step6.log cla4_tb_step6.cir > /dev/null 2>&1
grep -iE "errtot|pavg|pdp" cla4_tb_step6_correct_pdp_sch.log | head -3
grep -iE "errtot|pavg|pdp" cla4_tb_step6_correct_pdp_pex.log | head -3

echo "[8/11] Running Step 10 Formula fmax Characterization (FAILS in transient)..."
timeout 120 ngspice -b -o cla4_sch_formula_fmax.log cla4_sch_formula_fmax.cir > /dev/null 2>&1
timeout 120 ngspice -b -o cla4_pex_formula_fmax.log cla4_pex_formula_fmax.cir > /dev/null 2>&1
grep -iE "errtot" cla4_sch_formula_fmax.log | head -1
grep -iE "errtot" cla4_pex_formula_fmax.log | head -1

echo "[9/11] Running Step 10 Physical Passing fmax Verification (0 Errors)..."
timeout 120 ngspice -b -o cla4_sch_pass_0.980n.log cla4_sch_pass_0.980n.cir > /dev/null 2>&1
timeout 300 ngspice -b -o cla4_pex_pass_1.46n.log cla4_pex_pass_1.46n.cir > /dev/null 2>&1
grep -iE "errtot|pavg|pdp" cla4_sch_pass_0.980n.log | head -3
grep -iE "errtot|pavg|pdp" cla4_pex_pass_1.46n.log | head -3

echo "[10/11] Running Step 11 Baseline Registered Vectors (666.7 MHz)..."
timeout 300 ngspice -b -o cla4_tb_step11.log cla4_tb_step11.cir > /dev/null 2>&1
grep -iE "errtot|pavg|pdp" cla4_tb_step11.log | head -3

echo "[11/11] Generating Comprehensive Characterization Summary Table..."
python3 print_summary.py
