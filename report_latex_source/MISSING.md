# MISSING.md: values and figures the report needs but that do not exist (yet)

| # | Item | Report location | Why missing / what is needed |
|---|---|---|---|
| 4 | Vivado utilization, timing and schematic screenshots | Fig. 12 | No Vivado project, .rpt or .bit exists anywhere under VLSI (MANIFEST item 2). |
| 5 | FPGA board screenshots for cla4 and cla8 | Fig. 12 | Not found. |
| 6 | Scope signal, mode, inputs, expected and observed values | Fig. 13, Table IX | The photos are from a peer's setup. Your guesses (cla4 bit 3, cla8 bit 7, 2 x cla4) are shown only as "assumed". No photo shows the 2 x cla4 (mode 1) case. |
| 7 | Evidence that 0.980 ns / 1.460 ns are the *highest* 0-error clocks | Q10 text | Only the passing logs exist; there is no log of a failing neighbouring period (for example 1.45 ns). The report says "0-error clock", not "highest". |
| 8 | Evidence for the ~50 % post-layout power cause | Q11 text | No experiment isolates the DFF and clock-network capacitance for power. It is worded as a hypothesis. |
| 10 | Schematic C0 rise to C4 rise delay | Table V | Not measured in cla4_tb_step9_sch.log under that name ("--" in the table). |
| - | (resolved 2 Dec) | Figs. 4, 10, 11 | The three long decks were re-run with your OK for a 600 s timeout; measurements match the original logs. GTKWave, Magic and ngspice figures are now real WSLg window screenshots (captured with `scripts/capwin.ps1`). |
