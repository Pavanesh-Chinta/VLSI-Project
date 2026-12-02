* cells_pex.sp -- Master PEX netlist library for post-layout simulations
* Generated from MAGIC extracted layouts using TSMC 180nm SCN6M_DEEP.09 PDK
* Format: NGSPICE compatible, scale off, full parasitic extraction (cthresh=0, rthresh=0)

* 1. BSIM3 Level 8 Device Models (NFET and PFET)
.include models_pex.sp

* 2. Leaf Logic Cells
.include inv_pex.spice
.include nand2_pex.spice
.include nand3_pex.spice
.include nand4_pex.spice
.include aoi21_pex.spice
.include tg_pex.spice
.include tgmux_pex.spice
.include loadinv_pex.spice

* 3. Building Blocks & Composite Subcircuits
.include pgbit_pex.spice
.include sumbit_pex.spice
.include carry4_pex.spice
.include cla4_core_pex.spice
.include dff_pex.spice
.include cla4_reg_pex.spice
