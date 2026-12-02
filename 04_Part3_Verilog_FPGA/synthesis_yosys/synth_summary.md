# Yosys Synthesis Summary: 7-Series Xilinx FPGA Mapping
**Target Architecture**: Xilinx 7-Series (`xc7`)  
**Synthesis Tool**: Yosys 0.33 (git sha1 2584903a060)  
**Location**: `./part3/sim/yosys/`  
**Date**: November 13, 2026  

---

> [!IMPORTANT]
> **Toolchain Note**: This synthesis was performed using **Yosys (open-source synthesis suite)** targeting the Xilinx 7-series (`synth_xilinx -family xc7 -flatten`). Yosys provides exact mapped cell counts (LUTs, Flip-Flops, MUXes, I/O buffers) and gate-level functional netlists. However, Yosys does not run the proprietary Vivado static timing analysis engine. Therefore, **Vivado static timing summary (worst negative slack, setup/hold slack, critical path report) is currently pending** until Vivado is available.

---

## 1. Cell Resource Utilization Table

| Module | Top-Level Function | LUT2 | LUT3 | LUT4 | LUT5 | LUT6 | Total LUTs | MUXF7 / MUXF8 | FDRE / FDCE (FFs) | CARRY4 | BUFG | IBUF / OBUF | Total Cells | Sanity Check Status |
|:---|:---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| **`cla4`** | 4-bit combinational CLA core | 0 | 2 | 0 | 4 | 0 | **6** | 0 / 0 | **0** | 0 | 0 | 9 / 5 | 20 | PASS (Comb.) |
| **`cla4_reg`** | 4-bit registered CLA (Fig. 1i) | 0 | 2 | 0 | 4 | 0 | **6** | 0 / 0 | **14** (FDRE) | 0 | 1 | 10 / 5 | 36 | **PASS (14 FFs match)** |
| **`cla8_simd_core`** | 8-bit SIMD combinational core | 4 | 7 | 2 | 2 | 7 | **22** | 3 / 1 | **0** | 0 | 0 | 18 / 10 | 54 | PASS (Comb.) |
| **`cla8_base_core`** | 8-bit baseline combinational core | 1 | 5 | 0 | 4 | 5 | **15** | 2 / 0 | **0** | 0 | 0 | 17 / 9 | 43 | PASS (Comb.) |
| **`cla8_simd`** | 8-bit registered SIMD adder | 0 | 6 | 3 | 3 | 5 | **17** | 3 / 1 | **28** (FDRE) | 0 | 1 | 19 / 10 | 79 | **PASS (28 FFs match)** |
| **`cla8_base`** | 8-bit registered baseline adder | 1 | 5 | 0 | 4 | 5 | **15** | 2 / 0 | **26** (FDRE) | 0 | 1 | 18 / 9 | 71 | **PASS (26 FFs match)** |

---

## 2. Flip-Flop Sanity Check Verification

- **`cla4_reg`**:
  - Expected: 14 flip-flops (Inputs: 4 for $a$, 4 for $b$, 1 for $cin = 9$; Outputs: 4 for $sum$, 1 for $cout = 5$; Total $= 14$).
  - Actual: **14 FDRE cells**. Matches expected count exactly.
- **`cla8_simd`**:
  - Expected: 28 flip-flops (Inputs: 8 for $a$, 8 for $b$, 1 for $cin$, 1 for $simd\_mode = 18$; Outputs: 8 for $sum$, 1 for $cout0$, 1 for $cout1 = 10$; Total $= 28$).
  - Actual: **28 FDRE cells**. Matches expected count exactly.
- **`cla8_base`**:
  - Expected: 26 flip-flops (Inputs: 8 for $a$, 8 for $b$, 1 for $cin = 17$; Outputs: 8 for $sum$, 1 for $cout = 9$; Total $= 26$).
  - Actual: **26 FDRE cells**. Matches expected count exactly.

No flip-flop count differed from expectation.

---

## 3. Post-Synthesis Functional Simulation

The original testbenches (`tb_cla4.v` and `tb_cla8.v`) were compiled directly with the synthesized netlists (`*_synth.v`) and the Xilinx cell simulation model (`/usr/share/yosys/xilinx/cells_sim.v`).

### 3.1 `tb_cla4` Post-Synthesis Run
- Command:
  ```bash
  iverilog -g2005 -Wall -o tb4_synth /usr/share/yosys/xilinx/cells_sim.v cla4_synth.v cla4_reg_synth.v ../../tb_cla4.v
  vvp tb4_synth | tee tb4_synth.log
  ```
- Result:
  ```
  Exhaustive test : comb errors = 0, registered errors = 0 (512 vectors)
  Critical vector, Cin=0 : sum=1111 cout=0 (expect 1111, 0)
  Critical vector, Cin=1 : sum=0000 cout=1 (expect 0000, 1)
  RESULT: PASS
  ```

### 3.2 `tb_cla8` Post-Synthesis Run
- Command:
  ```bash
  iverilog -g2005 -Wall -o tb8_synth /usr/share/yosys/xilinx/cells_sim.v cla8_simd_core_synth.v cla8_base_core_synth.v cla8_simd_synth.v cla8_base_synth.v ../../tb_cla8.v
  vvp tb8_synth | tee tb8_synth.log
  ```
- Result:
  ```
  Test 1 exhaustive combinational (262144 vectors): errors so far = 0
  Test 2 directed registered vectors done: errors so far = 0
  Test 3 random registered vectors done
  Registered vectors applied = 2010, total errors = 0
  RESULT: PASS
  ```

No testbench changes were required as module names and port interfaces directly matched the synthesized netlists.
