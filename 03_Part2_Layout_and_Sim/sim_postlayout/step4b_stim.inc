* Shared 10-cycle switching stimulus for Step 4(b) power comparison
* Identical switching activity across cla8_base, cla8_simd (mode 0), and cla8_simd (mode 1)
* Power averaged over 10 cycles: FROM={2*Tclk} TO={12*Tclk}

.param tr=50p
Vdd vdd 0 1.8

* 13 vectors (k=0..12) transitioning at k*Tclk:
* k=0:  A=00 B=00 cin=0
* k=1:  A=FF B=00 cin=0
* k=2:  A=FF B=00 cin=1
* k=3:  A=FF B=00 cin=0
* k=4:  A=0F B=01 cin=0
* k=5:  A=F0 B=10 cin=0
* k=6:  A=55 B=AA cin=1
* k=7:  A=AA B=55 cin=0
* k=8:  A=3C B=C5 cin=0
* k=9:  A=C3 B=3A cin=1
* k=10: A=FF B=FF cin=1
* k=11: A=00 B=00 cin=0
* k=12: A=FF B=00 cin=1

Va0 a0 0 PWL(0 0 {1*Tclk} 0 {1*Tclk+tr} 1.8 {5*Tclk} 1.8 {5*Tclk+tr} 0 {6*Tclk} 0 {6*Tclk+tr} 1.8 {7*Tclk} 1.8 {7*Tclk+tr} 0 {9*Tclk} 0 {9*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0 {12*Tclk} 0 {12*Tclk+tr} 1.8)
Va1 a1 0 PWL(0 0 {1*Tclk} 0 {1*Tclk+tr} 1.8 {5*Tclk} 1.8 {5*Tclk+tr} 0 {7*Tclk} 0 {7*Tclk+tr} 1.8 {8*Tclk} 1.8 {8*Tclk+tr} 0 {9*Tclk} 0 {9*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0 {12*Tclk} 0 {12*Tclk+tr} 1.8)
Va2 a2 0 PWL(0 0 {1*Tclk} 0 {1*Tclk+tr} 1.8 {5*Tclk} 1.8 {5*Tclk+tr} 0 {6*Tclk} 0 {6*Tclk+tr} 1.8 {7*Tclk} 1.8 {7*Tclk+tr} 0 {8*Tclk} 0 {8*Tclk+tr} 1.8 {9*Tclk} 1.8 {9*Tclk+tr} 0 {10*Tclk} 0 {10*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0 {12*Tclk} 0 {12*Tclk+tr} 1.8)
Va3 a3 0 PWL(0 0 {1*Tclk} 0 {1*Tclk+tr} 1.8 {5*Tclk} 1.8 {5*Tclk+tr} 0 {7*Tclk} 0 {7*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0 {12*Tclk} 0 {12*Tclk+tr} 1.8)

Va4 a4 0 PWL(0 0 {1*Tclk} 0 {1*Tclk+tr} 1.8 {4*Tclk} 1.8 {4*Tclk+tr} 0 {5*Tclk} 0 {5*Tclk+tr} 1.8 {7*Tclk} 1.8 {7*Tclk+tr} 0 {8*Tclk} 0 {8*Tclk+tr} 1.8 {9*Tclk} 1.8 {9*Tclk+tr} 0 {10*Tclk} 0 {10*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0 {12*Tclk} 0 {12*Tclk+tr} 1.8)
Va5 a5 0 PWL(0 0 {1*Tclk} 0 {1*Tclk+tr} 1.8 {4*Tclk} 1.8 {4*Tclk+tr} 0 {5*Tclk} 0 {5*Tclk+tr} 1.8 {6*Tclk} 1.8 {6*Tclk+tr} 0 {7*Tclk} 0 {7*Tclk+tr} 1.8 {8*Tclk} 1.8 {8*Tclk+tr} 0 {10*Tclk} 0 {10*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0 {12*Tclk} 0 {12*Tclk+tr} 1.8)
Va6 a6 0 PWL(0 0 {1*Tclk} 0 {1*Tclk+tr} 1.8 {4*Tclk} 1.8 {4*Tclk+tr} 0 {5*Tclk} 0 {5*Tclk+tr} 1.8 {7*Tclk} 1.8 {7*Tclk+tr} 0 {9*Tclk} 0 {9*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0 {12*Tclk} 0 {12*Tclk+tr} 1.8)
Va7 a7 0 PWL(0 0 {1*Tclk} 0 {1*Tclk+tr} 1.8 {4*Tclk} 1.8 {4*Tclk+tr} 0 {5*Tclk} 0 {5*Tclk+tr} 1.8 {6*Tclk} 1.8 {6*Tclk+tr} 0 {7*Tclk} 0 {7*Tclk+tr} 1.8 {8*Tclk} 1.8 {8*Tclk+tr} 0 {9*Tclk} 0 {9*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0 {12*Tclk} 0 {12*Tclk+tr} 1.8)

Vb0 b0 0 PWL(0 0 {4*Tclk} 0 {4*Tclk+tr} 1.8 {5*Tclk} 1.8 {5*Tclk+tr} 0 {7*Tclk} 0 {7*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0)
Vb1 b1 0 PWL(0 0 {6*Tclk} 0 {6*Tclk+tr} 1.8 {7*Tclk} 1.8 {7*Tclk+tr} 0 {8*Tclk} 0 {8*Tclk+tr} 1.8 {9*Tclk} 1.8 {9*Tclk+tr} 0 {10*Tclk} 0 {10*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0)
Vb2 b2 0 PWL(0 0 {7*Tclk} 0 {7*Tclk+tr} 1.8 {9*Tclk} 1.8 {9*Tclk+tr} 0 {10*Tclk} 0 {10*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0)
Vb3 b3 0 PWL(0 0 {6*Tclk} 0 {6*Tclk+tr} 1.8 {7*Tclk} 1.8 {7*Tclk+tr} 0 {9*Tclk} 0 {9*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0)

Vb4 b4 0 PWL(0 0 {5*Tclk} 0 {5*Tclk+tr} 1.8 {6*Tclk} 1.8 {6*Tclk+tr} 0 {7*Tclk} 0 {7*Tclk+tr} 1.8 {8*Tclk} 1.8 {8*Tclk+tr} 0 {9*Tclk} 0 {9*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0)
Vb5 b5 0 PWL(0 0 {6*Tclk} 0 {6*Tclk+tr} 1.8 {7*Tclk} 1.8 {7*Tclk+tr} 0 {9*Tclk} 0 {9*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0)
Vb6 b6 0 PWL(0 0 {7*Tclk} 0 {7*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0)
Vb7 b7 0 PWL(0 0 {6*Tclk} 0 {6*Tclk+tr} 1.8 {7*Tclk} 1.8 {7*Tclk+tr} 0 {8*Tclk} 0 {8*Tclk+tr} 1.8 {9*Tclk} 1.8 {9*Tclk+tr} 0 {10*Tclk} 0 {10*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0)

Vcin cin 0 PWL(0 0 {2*Tclk} 0 {2*Tclk+tr} 1.8 {3*Tclk} 1.8 {3*Tclk+tr} 0 {6*Tclk} 0 {6*Tclk+tr} 1.8 {7*Tclk} 1.8 {7*Tclk+tr} 0 {9*Tclk} 0 {9*Tclk+tr} 1.8 {11*Tclk} 1.8 {11*Tclk+tr} 0 {12*Tclk} 0 {12*Tclk+tr} 1.8)
