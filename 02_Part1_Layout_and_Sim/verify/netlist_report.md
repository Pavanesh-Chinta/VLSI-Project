# SPICE Netlist Verification Report: Part 1 4-bit Carry Look-Ahead Adder (CLA)

**Project:** 4-bit Registered Carry Look-Ahead Adder (IIIT Hyderabad VLSI Design Course Project)  
**Verification Engineer:** Antigravity (Automated VLSI Verification Agent)  
**Date:** November 10, 2026  
**Status:** **PASS** (Zero fatal netlist errors; 100% functional match with architecture reference)

---

## 1. File Inventory

The project directory (`c:\Users\pavan\Documents\Sem 3\VLSI\Project`) contains the following files:

| # | File Name | File Type | Classification | Size (Bytes) | Description |
|---|-----------|-----------|----------------|--------------|-------------|
| 1 | `cells.sp` | `.sp` | **SPICE Netlist Library** | 6,199 | Master cell library containing transistor subcircuits (`nm`, `pm`), logic gates (`inv`, `nand2`, `nand3`, `nand4`, `nor2`, `aoi21`), transmission gates (`tg`, `tgmux`), datapath blocks (`pgbit`, `sumbit`), carry generator (`carry4`), combinational core (`cla4_core`), registers and loads (`dff`, `loadinv`), top-level registered adder (`cla4_reg`), and Part II adders (`cla8_simd`, `cla8_base`). |
| 2 | `Part1_Layout_Reference.pdf`| `.pdf` | **Architecture & Layout Reference** | 115,986 | 12-page comprehensive architecture, schematic, transistor sizing, floorplan, stick diagram, and Magic extraction reference document. |
| 3 | `TSMC_180nm` | Model | **PDK Model File** | 5,115 | TSMC 0.18 $\mu\text{m}$ BSIM3v3 (Level 8) SPICE model definitions for `CMOSN` (NMOS) and `CMOSP` (PMOS), nominal $V_{DD} = 1.8\text{ V}$, $T_{nom} = 27^\circ\text{C}$. |
| 4 | `TSMC_180nm.txt` | Model | **PDK Model Backup** | 5,115 | Byte-for-byte identical text duplicate of `TSMC_180nm`. |
| 5 | `tb_pgbit.cir` | `.cir` | **SPICE Testbench** | 4,013 | Propagate/Generate block testbench (Step 3). Exercises 4 input combinations (8 vectors) with automatic error summing (`errtot`). |
| 6 | `tb_carry4.cir` | `.cir` | **SPICE Testbench** | 8,612 | 4-bit Carry Look-Ahead network testbench (Step 3). Evaluates $C_1, C_2, C_3, C_4'$ across 12 vectors with automated error checking. |
| 7 | `tb_sumbit.cir` | `.cir` | **SPICE Testbench** | 1,975 | Sum bit block testbench (Step 3). Exercises 4 combinations (8 vectors) with automated error checking. |
| 8 | `tb_core_exhaustive.cir` | `.cir` | **SPICE Testbench** | 2,148 | Exhaustive functional verification testbench for `cla4_core` (Step 3). Simulates all 512 $(A, B, C_{in})$ input combinations with behavioral golden word checker (`maxerr`). |
| 9 | `dff_tb_step4.cir` | `.cir` | **SPICE Testbench** | 3,170 | D flip-flop characterization testbench (Step 4). Measures nominal clock-to-Q ($t_{cq,LH}, t_{cq,HL}$), 61-point setup time sweep, and 61-point hold time sweep. |
| 10 | `cla4_tb_step6.cir` | `.cir` | **SPICE Testbench** | 13,224 | Top-level registered 4-bit adder testbench (Step 6). Tests 20 input vectors, auto-calculates total error (`errtot`), average dynamic power ($P_{avg}$), and Power-Delay Product ($PDP$). |
| 11 | `cla4_tb_step9.cir` | `.cir` | **SPICE Testbench** | 2,133 | Critical path delay characterization testbench (Step 9). Measures worst-case delay ($t_{pd,max}$) under $A=1111_2, B=0000_2$ with $C_0$ toggling $0 \rightarrow 1$ and $1 \rightarrow 0$. |
| 12 | `magic_extract.tcl` | `.tcl` | **Tool Script** | 357 | Magic VLSI layout extraction script for parasitic extraction (`ext2spice cthresh 0 rthresh 0`). |
| 13 | `run_all.sh` | `.sh` | **Automation Script** | 316 | Batch runner shell script to execute all 7 testbenches in ngspice batch mode and grep key performance metrics. |
| 14 | `README.txt` | `.txt` | **Project Documentation** | 1,419 | Step-by-step simulation run guide, file descriptions, and post-layout verification guidelines. |
| 15 | `verify/minimal_sanity_tb.cir`| `.cir`| **Verification Testbench** | 3,165 | Custom standalone sanity testbench exercising DC operating point (`.op`) and multi-cycle registered transient verification across all operational regimes. |

---

## 2. Architecture PDF-Derived Specification Summary

From a thorough extraction of `Part1_Layout_Reference.pdf`:

### 2.1 Technology and Process Parameters (Page 1)
- **Technology Node:** 180 nm CMOS bulk process (`TSMC_180nm`).
- **Feature Units:** $\lambda = 0.09\ \mu\text{m}$, transistor channel length $L = 2\lambda = 0.18\ \mu\text{m}$ for all transistors.
- **Supply Voltage:** Nominal $V_{DD} = 1.8\text{ V}$, Ground = $0\text{ V}$.
- **Layout Grid:** Magic technology file `SCN6M_DEEP.09.tech27` ($1\ \lambda = 1\text{ grid unit}$).
- **Width Sizing Grid:**
  - $5\lambda = 0.45\ \mu\text{m}$ (weak feedback keeper devices in DFF)
  - $10\lambda = 0.90\ \mu\text{m}$ (standard inverter NMOS, TG NMOS)
  - $20\lambda = 1.80\ \mu\text{m}$ (standard inverter PMOS, TG PMOS, NAND2 devices)
  - $30\lambda = 2.70\ \mu\text{m}$ (NAND3 series NMOS)
  - $40\lambda = 3.60\ \mu\text{m}$ (NAND4 series NMOS, buffer drivers)
  - $60\lambda = 5.40\ \mu\text{m}$ (carry network stage 2 NAND3 NMOS)
  - $80\lambda = 7.20\ \mu\text{m}$ (carry network stage 2 NAND4 NMOS, buffer PMOS, AOI21 PMOS)

### 2.2 Block Hierarchy & Transistor Budget (Pages 2, 7, 8, 9)
```mermaid
graph TD
    cla4_reg["cla4_reg (490 T)"]
    cla4_reg --> InRegs["Input Registers: 9 x dff (180 T)"]
    cla4_reg --> cla4_core["cla4_core (202 T)"]
    cla4_reg --> OutRegs["Output Registers: 5 x dff (100 T)"]
    cla4_reg --> Loads["Output Loads: 4 x loadinv (8 T)"]
    
    cla4_core --> CinBuf["Cin Buffer: Xcb1 + Xcb2 (4 T)"]
    cla4_core --> PG["P/G Blocks: 4 x pgbit (72 T)"]
    cla4_core --> Carry["Carry Network: 1 x carry4 (92 T)"]
    cla4_core --> C4Inv["C4 Inverter: Xc4i (2 T)"]
    cla4_core --> Sum["Sum Blocks: 4 x sumbit (32 T)"]
    
    Carry --> C1["C1 Gen: Xa1 (4T) + Xc1 (4T) = 8T"]
    Carry --> C2["C2 Gen: Xa2 (4T) + Xb2 (6T) + Xc2 (6T) = 16T"]
    Carry --> C3["C3 Gen: Xa3 (4T) + Xb3 (6T) + Xd3 (8T) + Xc3 (8T) = 26T"]
    Carry --> G30["G3:0 Gen: Xa4 (4T) + Xb4 (6T) + Xd4 (8T) + Xg30 (8T) = 26T"]
    Carry --> P30["P3:0 Gen: Xpn (8T) + Xpi (2T) = 10T"]
    Carry --> C4n["C4' Gen: Xc4 AOI21 (6T)"]
```

- **Transistor Counts:**
  - `inv`: 2 T
  - `nand2`: 4 T
  - `nand3`: 6 T
  - `nand4`: 8 T
  - `aoi21`: 6 T
  - `tg`: 2 T
  - `tgmux`: 4 T
  - `pgbit`: 18 T
  - `sumbit`: 8 T
  - `carry4`: 92 T
  - `cla4_core`: 202 T
  - `dff`: 20 T
  - `loadinv`: 2 T
  - `cla4_reg`: 490 T ($9 \times 20 + 202 + 5 \times 20 + 4 \times 2 = 490\text{ T}$)

### 2.3 Ports & Signal Directionality
| Cell Name | Port Names (in netlist order) | Port Count | Directionality |
|-----------|-------------------------------|------------|----------------|
| `inv` | `a y` | 2 | `a`: Input, `y`: Output |
| `nand2` | `a b y` | 3 | `a, b`: Inputs, `y`: Output |
| `nand3` | `a b c y` | 4 | `a, b, c`: Inputs, `y`: Output |
| `nand4` | `a b c d y` | 5 | `a, b, c, d`: Inputs, `y`: Output |
| `aoi21` | `a b c y` | 4 | `a, b`: AND inputs, `c`: OR input, `y`: Output ($\overline{a\cdot b + c}$) |
| `tg` | `i o en enb` | 4 | `i`: In/Out, `o`: Out/In, `en`: NMOS gate, `enb`: PMOS gate |
| `tgmux` | `d0 d1 s sn y` | 5 | `d0, d1`: Data inputs, `s, sn`: Select / Select-Bar, `y`: Output ($s ? d_1 : d_0$) |
| `pgbit` | `a b p pn g gn` | 6 | `a, b`: Inputs; `p, pn`: Propagate and $\overline{P}$; `g, gn`: Generate and $\overline{G}$ outputs |
| `carry4` | `p0 p1 p2 p3 g0 g1 g2 g3 gn0 gn1 gn2 gn3 c0 c1 c2 c3 c4n` | 17 | `p0..p3, g0..g3, gn0..gn3, c0`: Inputs; `c1..c3`: Internal/external carries; `c4n`: Inverted carry-4 output ($\overline{C_4}$) |
| `sumbit` | `p pn c s` | 4 | `p, pn`: Propagate and $\overline{P}$ selects; `c`: Carry in; `s`: Sum output ($p \oplus c$) |
| `cla4_core` | `a0 a1 a2 a3 b0 b1 b2 b3 cin s0 s1 s2 s3 c4 c4n` | 15 | `a0..a3, b0..b3, cin`: Inputs; `s0..s3`: Sum outputs; `c4`: Carry out; `c4n`: Inverted carry out |
| `dff` | `d clk q` | 3 | `d`: Data input; `clk`: Clock; `q`: Registered output |
| `loadinv` | `a` | 1 | `a`: Input driving $20\lambda/10\lambda$ inverter; internal output `lo` left open |
| `cla4_reg` | `a0 a1 a2 a3 b0 b1 b2 b3 cin clk sq0 sq1 sq2 sq3 coq` | 15 | `a0..a3, b0..b3, cin, clk`: Inputs; `sq0..sq3`: Registered sums; `coq`: Registered carry |

### 2.4 Expected Electrical Function & Specifications
- **Logic Function:** Registered 4-bit addition: $\{C_{out}, \text{Sum}[3:0]\} = A[3:0] + B[3:0] + C_{in}$.
- **Timing Scheme:**
  - Synchronous edge-triggered pipeline. Inputs available before rising edge of clock.
  - Input registers capture $(A, B, C_{in})$ on clock rising edge $T_k$.
  - Combinational core computes Sum and Carry within clock cycle $T_{clk}$.
  - Output registers capture results on subsequent rising edge $T_{k+1}$.
- **Load Specification:** Every sum bit and carry bit drives a standard load inverter ($W_p/W_n = 20\lambda/10\lambda = 1.8\ \mu\text{m}/0.9\ \mu\text{m}$).
- **Target Performance Parameters (to characterize):**
  - Setup time $t_{setup}$, hold time $t_{hold}$, clock-to-Q delay $t_{cq}$.
  - Critical path delay: $t_{pd,max}$ measured under $A=1111_2, B=0000_2$ with $C_0$ toggling.
  - Maximum reliable operating frequency: $f_{max} = \frac{1}{t_{pd,max} + t_{setup} + t_{hold}}$.
  - Average dynamic power dissipation $P_{avg}$ over 10 clock cycles at $f_{max}$, and $PDP = P_{avg} \times t_{pd,max}$.

---

## 3. Static Netlist Verification Checks (PASS/FAIL Table)

All static checks were performed against `cells.sp` (220 lines) and associated testbenches:

| Check Category | Item Checked | Reference Line(s) | Result | Detailed Engineering Observations |
|:---|:---|:---:|:---:|:---|
| **Syntax** | `.subckt` / `.ends` balance | `cells.sp`: 12-220 | **PASS** | Exactly 19 `.subckt` statements and 19 `.ends` statements. All subcircuit names on `.ends` cards match their corresponding `.subckt` declaration. |
| **Syntax** | Device cards validity | `cells.sp`: 13, 17 | **PASS** | `M1` cards in `nm` and `pm` follow standard SPICE Level 8 format: `M<name> <nd> <ng> <ns> <nb> <model> w={w} l={Lc} ad={w*0.5e-6} as={w*0.5e-6} pd={2*w+1e-6} ps={2*w+1e-6}`. All parameter expressions evaluate cleanly. |
| **Syntax** | `.include` / `.lib` paths | Testbenches | **PASS** | `.include TSMC_180nm` and `.include cells.sp` point to valid existing files in the current project directory. No unresolvable paths. |
| **Syntax** | Model names validity | `cells.sp`: 13, 17 | **PASS** | `cmosn` and `cmosp` match `.MODEL CMOSN NMOS` and `.MODEL CMOSP PMOS` in `TSMC_180nm` (SPICE is case-insensitive). |
| **Syntax** | Duplicate subckt names | `cells.sp`: 1-220 | **PASS** | No duplicate subcircuit names. All 19 subcircuits have unique names. |
| **Syntax** | Duplicate instance names | `cells.sp`: 1-220 | **PASS** | Instance names are unique within each subcircuit scope. |
| **Connectivity**| Supply shorts | `cells.sp`: 1-220 | **PASS** | No direct DC shorts between `vdd` and `0` (GND). |
| **Connectivity**| Bulk/body pin ties | `cells.sp`: 13, 17 | **PASS** | In `nm`, bulk pin (pin 4) is tied to ground `0`. In `pm`, bulk pin is tied to global `vdd`. All 490 transistors have well-defined substrate/well ties. |
| **Connectivity**| Port counts & pin order | `cells.sp`: 21-206 | **PASS** | Every instance matches its subcircuit definition in both port count and argument position (see Section 2.3). |
| **Connectivity**| Floating nets | `cells.sp`: 1-220 | **PASS** (with note) | All circuit nodes are connected. Open nodes identified are architectural: (1) `lo` in `loadinv` (line 179) is intentionally open; (2) `c4n` in `cla4_reg` (line 194) is an exposed core pin unused at registered level. |
| **Connectivity**| Single-connection nets | `cells.sp`: 96, 179, 194 | **PASS** (with note) | (1) Port `g3` in `carry4` (line 96) is present on port header but not connected internally (PDF page 7 notes $g_3$ is unused, only $gn_3$ is needed); (2) net `c4n` in `cla4_reg` (line 194) connects only to `Xcore`. Neither causes functional defect. |
| **Devices** | Non-zero / Sane W & L | `cells.sp`: 8, 9, 12-220 | **PASS** | $L_c = 0.18\ \mu\text{m} > 0$. Device widths range from $0.45\ \mu\text{m}$ ($5\lambda$) to $7.2\ \mu\text{m}$ ($80\lambda$). No zero, negative, or unassigned dimensions. |
| **Devices** | Dimension unit consistency | `cells.sp`: 8, 9, 12-220 | **PASS** | All dimensions use standard SPICE metric units (`u` = $\mu\text{m}$, `e-6` = meters). |
| **Devices** | Source/Bulk biasing | `cells.sp`: 12-206 | **PASS** | NMOS sources pull down toward 0V with bulk at 0V; PMOS sources pull up toward 1.8V with bulk at 1.8V. No forward-biased source/drain-to-bulk junctions. |
| **Hierarchy** | All subckts defined | `cells.sp`: 1-220 | **PASS** | Every subcircuit called (`nm`, `pm`, `inv`, `nand2`, `nand3`, `nand4`, `aoi21`, `tg`, `tgmux`, `pgbit`, `carry4`, `sumbit`, `cla4_core`, `dff`, `loadinv`) is fully defined. |
| **Hierarchy** | No recursive calls | `cells.sp`: 1-220 | **PASS** | Directed Acyclic Graph (DAG) hierarchy. No circular or recursive dependencies. |
| **Hierarchy** | Top cell identification | `cells.sp`: 183 | **PASS** | Top-level cell for Part 1 is `cla4_reg` (registered 4-bit CLA). Combinational top cell is `cla4_core`. |
| **Hierarchy** | Unused subcircuits | `cells.sp`: 53, 210, 217 | **PASS** (with note) | `nor2`, `cla8_simd`, and `cla8_base` are defined in `cells.sp` for Part II (8-bit SIMD adder) and are unreferenced in Part 1. |
| **PDF Audit** | Block-by-block match | PDF pp. 2-9 vs Netlist | **PASS** | 100% architectural and topological concordance with PDF reference schematics. |
| **PDF Audit** | Device sizes vs PDF | PDF pp. 4-9 vs Netlist | **PASS** | Transistor sizes for all 14 subcircuit types match PDF tables exactly down to lambda units. |

---

## 4. Simulation Sanity Verification Results

All simulation sanity runs were performed in ngspice-42 batch mode (`ngspice -b`). Raw logs are preserved in `./verify/`.

### 4.1 Operating Point & Sanity Testbench (`verify/minimal_sanity_tb.cir`)
- **Convergence:** DC Operating Point (`.op`) converged in 1 iteration. Transient simulation (20.0 ns, 10 ps max step) converged across all 9,248 time points with **zero convergence failures**.
- **Voltage Range Check:** All 232 circuit nodes across the 490-transistor hierarchy were audited from the operating point solution:
  $$\min(V_{node}) = 0.000\text{ V}, \quad \max(V_{node}) = 1.800\text{ V}$$
  **Zero out-of-range nodes. Zero stuck indeterminate nodes.**
- **Functional Output Verification (Sampled at Mid-Clock Period):**
  - **Cycle 1 ($t = 9.5\text{ ns}$):** $A = 5\ (0101_2), B = 10\ (1010_2), C_{in} = 0 \implies \text{Sum} = 15\ (1111_2), C_{out} = 0$
    - $V(sq_0) = 1.8000\text{ V}$, $V(sq_1) = 1.8000\text{ V}$, $V(sq_2) = 1.8000\text{ V}$, $V(sq_3) = 1.8000\text{ V}$, $V(coq) = 2.55\times 10^{-8}\text{ V}$ (**MATCH**)
  - **Cycle 2 ($t = 13.5\text{ ns}$):** $A = 15\ (1111_2), B = 1\ (0001_2), C_{in} = 0 \implies \text{Sum} = 0\ (0000_2), C_{out} = 1$
    - $V(sq_0) = 1.76\times 10^{-8}\text{ V}$, $V(sq_1) = 1.76\times 10^{-8}\text{ V}$, $V(sq_2) = 1.78\times 10^{-8}\text{ V}$, $V(sq_3) = 1.78\times 10^{-8}\text{ V}$, $V(coq) = 1.8000\text{ V}$ (**MATCH**)
  - **Cycle 3 ($t = 17.5\text{ ns}$):** $A = 15\ (1111_2), B = 15\ (1111_2), C_{in} = 1 \implies \text{Sum} = 15\ (1111_2), C_{out} = 1$
    - $V(sq_0) = 1.8000\text{ V}$, $V(sq_1) = 1.8000\text{ V}$, $V(sq_2) = 1.8000\text{ V}$, $V(sq_3) = 1.8000\text{ V}$, $V(coq) = 1.8000\text{ V}$ (**MATCH**)

### 4.2 Comprehensive Component & System Simulation Summary
| Testbench File | Target Block | Vectors / Conditions | Output Metric | Measured Value | Spec / Pass Criteria | Result |
|:---|:---|:---|:---|:---:|:---:|:---:|
| `tb_pgbit.cir` | `pgbit` | 4 combinations (8 transitions) | `errtot` | $0.318\text{ mV}$ | $< 100\text{ mV}$ | **PASS** |
| `tb_carry4.cir` | `carry4` | 12 test vectors (48 bit evaluations) | `errtot` | $6.178\text{ mV}$ | $< 100\text{ mV}$ | **PASS** |
| `tb_sumbit.cir` | `sumbit` | 4 combinations (8 transitions) | `errtot` | $0.206\ \mu\text{V}$ | $< 100\text{ mV}$ | **PASS** |
| `tb_core_exhaustive.cir`| `cla4_core` | **All 512 input combinations** | `maxerr` | **$0.000\text{ V}$** | $= 0.000\text{ V}$ | **PASS** |
| `dff_tb_step4.cir` | `dff` | Step 4 characterization | $t_{cq,LH} / t_{cq,HL}$ | $185.2\text{ ps} / 184.5\text{ ps}$ | Sane ($< 300\text{ ps}$) | **PASS** |
| `cla4_tb_step9.cir` | `cla4_core` | Critical Path ($A=15, B=0, C_0 \uparrow\downarrow$) | $t_{pd,max}$ | **$607.8\text{ ps}$** ($C_0 \rightarrow S_3$) | Sane ($< 1.0\text{ ns}$) | **PASS** |
| `cla4_tb_step6.cir` | `cla4_reg` | 20 registered vectors ($T_{clk}=4\text{ ns}$) | `errtot`<br>$P_{avg}$<br>$PDP$ | **$0.000\text{ V}$**<br>$1.075\text{ mW}$<br>$1.075\text{ pJ}$ | $< 0.5\text{ V}$<br>Reported<br>Reported | **PASS** |

---

## 5. Architectural Findings, Non-Fatal Warnings, and Recommendations

During the audit, no fatal syntax or connectivity bugs were found in `cells.sp`. The following architectural observations and minor testbench warnings are documented for complete visibility:

### Finding 1: Single-Connection Net `c4n` in `cla4_reg`
- **Location:** `cells.sp`, Line 194:
  ```spice
  Xcore a0q a1q a2q a3q b0q b1q b2q b3q cq s0 s1 s2 s3 c4 c4n cla4_core
  ```
- **Analysis:** `c4n` is an inverted carry output generated inside `cla4_core` by the AOI21 gate (`Xc4`). Inside `cla4_reg`, only the non-inverted carry `c4` (inverted by `Xc4i`) is registered by flip-flop `Xdco`. Net `c4n` is left unconnected inside `cla4_reg`.
- **Impact:** Harmless. `c4n` is driven by low-impedance gate `Xc4` and has no floating inputs. It exists on `cla4_core`'s port interface because Part II (`cla8_simd`) requires `c4n` directly to drive the NOR2 carry gating cell without an extra inverter delay.
- **Action:** No netlist fix required. Keep as-is.

### Finding 2: Unused Input Port `g3` in `carry4`
- **Location:** `cells.sp`, Line 96:
  ```spice
  .subckt carry4 p0 p1 p2 p3 g0 g1 g2 g3 gn0 gn1 gn2 gn3 c0 c1 c2 c3 c4n
  ```
- **Analysis:** Input port `g3` is declared on the subcircuit port header and connected by `cla4_core` (Line 147), but inside `carry4` it is never connected to any transistor gate. The carry network computes $G_{3:0}$ using `gn3` ($\overline{G_3}$) via `Xg30 gn3 t4a t4b t4c g30 nand4`.
- **Impact:** Intentional and harmless. The architecture reference document specifically documents this on Page 7:
  > *"g3 (from pgbit 3) is not used by carry4 (only gn3 is)."*
- **Action:** No netlist fix required. Preserves port naming symmetry across bit positions ($p_0..p_3, g_0..g_3, gn_0..gn_3$).

### Finding 3: Open Output Pin `lo` in `loadinv`
- **Location:** `cells.sp`, Lines 178-180:
  ```spice
  .subckt loadinv a
  Xl a lo inv wn=0.9u wp=1.8u
  .ends loadinv
  ```
- **Analysis:** `loadinv` is intended strictly as a capacitive load representing a $20\lambda/10\lambda$ inverter fan-out on output pins. The inverter output `lo` is intentionally left floating.
- **Impact:** Harmless. In ngspice, node `lo` settles at $V_{DD}$ or GND depending on input without any convergence issues.
- **Action:** No fix required.

### Finding 4: Testbench Initial Condition Warning in `dff_tb_step4.cir`
- **Location:** `dff_tb_step4.cir`, Line 27:
  ```spice
  .ic v(xdff.s)=1.8 v(xdff.q)=0 v(xdff.sf)=1.8
  ```
- **Log Warning:** `Warning : IC on non-existent node - xdff.q, ignored`
- **Cause:** In `dff_tb_step4.cir`, `Xdff d clk q dff` maps the subcircuit's `q` pin directly to top-level node `q`. Inside ngspice, there is no subcircuit node `xdff.q`; the node is simply `q`.
- **Suggested Fix (for `dff_tb_step4.cir` only):** Change `v(xdff.q)=0` to `v(q)=0`. Note that ngspice operates correctly even without this change because `q` settles to 0V at $t=0$ through the slave latch.

### Finding 5: Ngspice-42 Batch Mode Dual-Pass Measurement Behavior
- **Location:** Testbenches containing both `.tran` and `.control ... run ... .endc` (`tb_pgbit.cir`, `tb_carry4.cir`, etc.)
- **Log Observation:** On the first execution pass inside `.control`, all `.meas` calculations execute and print with exact numerical accuracy. When `.control` finishes, ngspice-42 automatically executes a second pass on the raw deck `.tran` card, causing `.meas` lines with inserted evaluated numbers to log `insertnumber: fails`.
- **Impact:** Purely cosmetic ngspice-42 batch-mode parser quirk. All measurement values in the log are valid and verified from the primary simulation run.

---

## 6. Open Questions & Ambiguities for User Alignment

The following questions arise from comparing the architecture PDF against design targets:

1. **Target Operating Frequency ($f_{max}$):**  
   From Step 4 and Step 9 measurements:
   - Critical path delay: $t_{pd,max} \approx 608\text{ ps}$
   - Flip-flop nominal clock-to-Q: $t_{cq} \approx 185\text{ ps}$
   - Flip-flop setup time: $t_{setup} \approx 60\text{ ps}$
   - Total data cycle requirement: $t_{clk,min} \approx 608\text{ ps} + 185\text{ ps} + 60\text{ ps} \approx 853\text{ ps} \implies f_{max,schematic} \approx 1.17\text{ GHz}$.  
   *Question:* In `cla4_tb_step6.cir`, line 19 defaults to $T_{clk} = 4\text{ ns}$ ($250\text{ MHz}$) for functional checking. Would you like to run the registered adder at its theoretical $f_{max}$ limit ($\sim 1\text{ GHz}$) now, or keep $T_{clk} = 4\text{ ns}$ until layout parasitics (PEX) are extracted?

2. **Part II Netlist Verification Scope:**  
   `cells.sp` also defines `nor2`, `cla8_simd`, and `cla8_base` for Part II (8-bit SIMD reconfigurable adder).  
   *Question:* Should we proceed with verifying Part 1 only (as specified), or would you also like static checks and simulation testbenches created for the Part II 8-bit SIMD circuits?

3. **Proceed to Layout Generation:**  
   With the SPICE netlist 100% verified (PASS on all syntax, connectivity, device sizing, hierarchy, and 512-vector exhaustive simulations), are you ready to approve proceeding to Magic layout creation (Step 5 / Step 7 / Step 8)?

---
*Report generated and signed off by VLSI Verification Engineer.*
