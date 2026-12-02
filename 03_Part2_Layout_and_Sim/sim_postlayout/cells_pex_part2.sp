* cells_pex_part2.sp -- Master PEX netlist library for Part 2 post-layout simulations
* Includes Part 1 PEX leaf/core subcircuits + Part 2 nor2, cla8_base, cla8_simd PEX netlists

* 1. BSIM3 Level 8 Device Models (NFET and PFET, byte-for-byte from TSMC_180nm)
.include ../../sim/models_pex.sp

* 2. Part 1 Leaf Logic Cells
.include ../../sim/inv_pex.spice
.include ../../sim/nand2_pex.spice
.include ../../sim/nand3_pex.spice
.include ../../sim/nand4_pex.spice
.include ../../sim/aoi21_pex.spice
.include ../../sim/tg_pex.spice
.include ../../sim/tgmux_pex.spice
.include ../../sim/loadinv_pex.spice

* 3. Part 1 Building Blocks & 4-bit CLA Core
.include ../../sim/pgbit_pex.spice
.include ../../sim/sumbit_pex.spice
.include ../../sim/carry4_pex.spice
.include ../../sim/cla4_core_pex.spice

* 4. Part 2 Cells (NOR2 Carry-Gating Cell, Baseline 8-bit CLA, SIMD 8-bit CLA)
.include ../nor2_pex.spice
.include ../cla8_base_pex.spice
.include ../cla8_simd_pex.spice
