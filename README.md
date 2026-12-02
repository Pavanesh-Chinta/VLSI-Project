# VLSI Design Course Project, Monsoon 2026, IIIT Hyderabad

Chinta Pavanesh, Roll No. 2025102080

4-bit registered carry look-ahead adder (Part I), SIMD-reconfigurable 8-bit adder (Part II) and Verilog/FPGA implementation on the Boolean Board, XC7S50 (Part III), in the given 180 nm models.

## Folders

| Folder | Contents |
|---|---|
| `01_Report_PDF/` | Final report PDF |
| `report_latex_source/` | LaTeX source (`report.tex`) and `sources.md` (which log each number comes from) |
| `02_Part1_Layout_and_Sim/` | Part I: Magic layouts, LVS and extracted (PEX) netlists, Netgen reports, ngspice testbenches (schematic and post-layout) and logs |
| `03_Part2_Layout_and_Sim/` | Part II: nor2, `cla8_base` and `cla8_simd` layouts, netlists, testbenches and logs |
| `04_Part3_Verilog_FPGA/` | Verilog (`hdl/cla4.v`, `hdl/cla8.v`, testbenches), FPGA wrapper and XDC, Yosys synthesis, simulation logs |
| `05_Reference_Models/` | `cells.sp` (golden schematic netlist), the 180 nm model and the Magic tech file |
| `Stick_Diagrams/` | Stick diagrams of the basic gates (inv, nand2/3/4, aoi21, tg, tgmux, nor2) |
| `Vivado_Results/` | Vivado synthesis schematic and behavioural simulation, Boolean Board photos |
| `Figures/` | Images used in the report |

## Run

- Verilog: `iverilog -g2012 -o tb 04_Part3_Verilog_FPGA/hdl/tb_cla4.v 04_Part3_Verilog_FPGA/hdl/cla4.v && vvp tb`
- ngspice decks use relative `.include` paths from their original working folders (see the first lines of each `.cir`).
- Report: put `report.tex` in a folder two levels below `Figures/` (e.g. `01_Report_PDF/src/`) and run `pdflatex report.tex` twice.
