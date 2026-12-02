#!/bin/bash
set -e
cd "$(dirname "$0")"

CELLS="inv nand2 nand3 nand4 aoi21 tg tgmux pgbit sumbit loadinv dff carry4 cla4_core cla4_reg"

echo "=== DRC CHECK ==="
for cell in $CELLS; do
    echo -n "$cell: "
    ./run_drc.sh "$cell" | grep "DRC ERRORS:" || echo "ERROR running DRC"
done

echo "=== LVS CHECK ==="
for cell in $CELLS; do
    echo -n "$cell: "
    grep -E "Circuits match uniquely|Circuits match correctly" "comp_${cell}.out" | tail -1 || echo "NO MATCH"
done
