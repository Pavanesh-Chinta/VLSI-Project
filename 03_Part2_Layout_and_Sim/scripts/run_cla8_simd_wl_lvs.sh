#!/bin/bash
set -e
cd "$(dirname "$0")" || exit 1

echo "=== W/L-preserving Finger-Merge LVS on cla8_simd_lvs.spice (nor2 + cla8_simd) ==="
timeout 120 netgen -batch eval "
readnet spice sim/cells_wl_ref.spice 1
readnet spice cla8_simd_lvs.spice 2
permute default
property default
catch {netgen::global {1 nor2} 0}
catch {netgen::global {1 nor2} vdd}
catch {convert {1 nor2}}
catch {equate classes {1 cmosn} {2 nfet}}
catch {equate classes {1 cmosp} {2 pfet}}
catch {property {1 cmosn} delete as ad ps pd m}
catch {property {1 cmosp} delete as ad ps pd m}
catch {property {2 nfet} delete as ad ps pd m}
catch {property {2 pfet} delete as ad ps pd m}
catch {property {1 cmosp} parallel {w add} {l critical}}
catch {property {2 pfet} parallel {w add} {l critical}}
catch {property {1 cmosn} parallel {w add} {l critical}}
catch {property {2 nfet} parallel {w add} {l critical}}
compare {1 nor2} {2 nor2}
run
verify
catch {netgen::global {1 cla4_core} 0}
catch {netgen::global {1 cla4_core} vdd}
catch {convert {1 cla4_core}}
catch {equate nodes {1 cla4_core 0} {2 cla4_core Gnd}}
catch {equate classes {1 cla4_core} {2 cla4_core}}
catch {equate classes {1 nor2} {2 nor2}}
catch {netgen::global {1 cla8_simd} 0}
catch {netgen::global {1 cla8_simd} vdd}
catch {convert {1 cla8_simd}}
compare {1 cla8_simd} {2 cla8_simd}
run
verify
quit
" > lvs_cla8_simd_wl.log 2>&1

tail -n 60 lvs_cla8_simd_wl.log
