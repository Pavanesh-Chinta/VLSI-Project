* cells_pex.sp -- Master PEX netlist library for post-layout simulations in sim_fix
* Generated from MAGIC extracted layouts using TSMC 180nm SCN6M_DEEP.09 PDK

* 1. BSIM3 Level 8 Device Models (NFET and PFET)
.include ../sim/models_pex.sp

* 2. Leaf Logic Cells
.include ../sim/inv_pex.spice
.include ../sim/nand2_pex.spice
.include ../sim/nand3_pex.spice
.include ../sim/nand4_pex.spice
.include ../sim/aoi21_pex.spice
.include ../sim/tg_pex.spice
.include ../sim/tgmux_pex.spice
.include ../sim/loadinv_pex.spice

* 3. Building Blocks & Composite Subcircuits
.include ../sim/pgbit_pex.spice
.include ../sim/sumbit_pex.spice
.include ../sim/carry4_pex.spice
.include ../sim/cla4_core_pex.spice
.include ../sim/dff_pex.spice
.include ../sim/cla4_reg_pex.spice
