#!/bin/bash
# Reproduce Part 2 fixed power simulations (sim_fix/)
# Runs simulations ONE AT A TIME (timeout 600) and prints tables.
set -e
cd "$(dirname "$0")" || exit 1

echo "============================================================"
echo " Running Fixed Schematic Power Simulations (sim_fix/)"
echo " ONE AT A TIME (timeout 600)"
echo "============================================================"
cd sim_fix || exit 1
rm -f ./*.log

echo "--- [1/4] tb_cla8_step4b_base (578.03 MHz, Tclk=1730p) ---"
timeout 600 ngspice -b -o tb_cla8_step4b_base.log tb_cla8_step4b_base.cir > /dev/null 2>&1
grep -iE "iavg|pavg|pdp|edp" tb_cla8_step4b_base.log | head -n 10
tail -n 30 tb_cla8_step4b_base.log

echo "--- [2/4] tb_cla8_step4b_power (Mode 0, 578.03 MHz, Tclk=1730p) ---"
timeout 600 ngspice -b -o tb_cla8_step4b_power.log tb_cla8_step4b_power.cir > /dev/null 2>&1
grep -iE "iavg|pavg|pdp|edp" tb_cla8_step4b_power.log | head -n 10
tail -n 30 tb_cla8_step4b_power.log

echo "--- [3/4] tb_cla8_step4b_simd1 (Mode 1, 578.03 MHz, Tclk=1730p) ---"
timeout 600 ngspice -b -o tb_cla8_step4b_simd1.log tb_cla8_step4b_simd1.cir > /dev/null 2>&1
grep -iE "iavg|pavg|pdp|edp" tb_cla8_step4b_simd1.log | head -n 10
tail -n 30 tb_cla8_step4b_simd1.log

echo "--- [4/4] tb_cla8_step4b_simd1_1419p (Mode 1, 704.56 MHz, Tclk=1419.32p) ---"
timeout 600 ngspice -b -o tb_cla8_step4b_simd1_1419p.log tb_cla8_step4b_simd1_1419p.cir > /dev/null 2>&1
grep -iE "iavg|pavg|pdp|edp" tb_cla8_step4b_simd1_1419p.log | head -n 10
tail -n 30 tb_cla8_step4b_simd1_1419p.log

echo "============================================================"
echo " Print Final Tables (Table A & Table B)"
echo "============================================================"
timeout 60 python3 print_fix_tables.py
