* Chinta Pavanesh, 2025102080, VLSI Design 2026
* cells.sp -- static CMOS cell library for the 4-bit CLA (IIIT-H VLSI project)
* lambda = 0.09u, L = 2*lambda = 0.18u, VDD = 1.8 V, ground = node 0, supply = global vdd
* Reference inverter (load): Wn = 10*lambda = 0.9u, Wp = 20*lambda = 1.8u
* NOTE: instance syntax is  Xname node1 node2 ... SUBCKTNAME [param=value ...]
* NOTE: cmosn / cmosp must match the model names in your 180 nm tech file.

.global vdd
.param lam=0.09u
.param Lc=0.18u

* ---------------- leaf transistors ----------------
.subckt nm d g s params: w=0.9u
M1 d g s 0 cmosn w={w} l={Lc} ad={w*0.5e-6} as={w*0.5e-6} pd={2*w+1e-6} ps={2*w+1e-6}
.ends nm

.subckt pm d g s params: w=1.8u
M1 d g s vdd cmosp w={w} l={Lc} ad={w*0.5e-6} as={w*0.5e-6} pd={2*w+1e-6} ps={2*w+1e-6}
.ends pm

* ---------------- basic gates ----------------
.subckt inv a y params: wn=0.9u wp=1.8u
XN y a 0 nm w={wn}
XP y a vdd pm w={wp}
.ends inv

.subckt nand2 a b y params: wn=1.8u wp=1.8u
XN1 y a n1 nm w={wn}
XN2 n1 b 0 nm w={wn}
XP1 y a vdd pm w={wp}
XP2 y b vdd pm w={wp}
.ends nand2

.subckt nand3 a b c y params: wn=2.7u wp=1.8u
XN1 y a n1 nm w={wn}
XN2 n1 b n2 nm w={wn}
XN3 n2 c 0 nm w={wn}
XP1 y a vdd pm w={wp}
XP2 y b vdd pm w={wp}
XP3 y c vdd pm w={wp}
.ends nand3

.subckt nand4 a b c d y params: wn=3.6u wp=1.8u
XN1 y a n1 nm w={wn}
XN2 n1 b n2 nm w={wn}
XN3 n2 c n3 nm w={wn}
XN4 n3 d 0 nm w={wn}
XP1 y a vdd pm w={wp}
XP2 y b vdd pm w={wp}
XP3 y c vdd pm w={wp}
XP4 y d vdd pm w={wp}
.ends nand4

.subckt nor2 a b y params: wn=0.9u wp=3.6u
XN1 y a 0 nm w={wn}
XN2 y b 0 nm w={wn}
XP1 y a p1 pm w={wp}
XP2 p1 b vdd pm w={wp}
.ends nor2

* y = NOT( a*b + c )
.subckt aoi21 a b c y params: wn=1.8u wp=3.6u
XN1 y a n1 nm w={wn}
XN2 n1 b 0 nm w={wn}
XN3 y c 0 nm w={wn}
XP1 y c p1 pm w={wp}
XP2 p1 a vdd pm w={wp}
XP3 p1 b vdd pm w={wp}
.ends aoi21

* ---------------- transmission gate and TG mux ----------------
.subckt tg i o en enb params: wn=0.9u wp=1.8u
XN i en o nm w={wn}
XP i enb o pm w={wp}
.ends tg

* y = s ? d1 : d0   (sn = complement of s)
.subckt tgmux d0 d1 s sn y params: wn=0.9u wp=1.8u
XT1 d1 y s sn tg wn={wn} wp={wp}
XT0 d0 y sn s tg wn={wn} wp={wp}
.ends tgmux

* ---------------- P/G block (one bit): p, p', g, g' ----------------
* p = a xor b via TG mux (b selects a or a'), restored by two inverters
.subckt pgbit a b p pn g gn
Xia a an inv
Xib b bn inv
Xmx a an b bn x tgmux
Xp1 x pn inv wn=0.9u wp=1.8u
Xp2 pn p inv wn=1.8u wp=3.6u
Xg1 a b gn nand2
Xg2 gn g inv wn=0.9u wp=1.8u
.ends pgbit

* ---------------- carry network ----------------
* C1..C3 : fully expanded NAND-NAND.   C4' = AOI21(P3:0, c0, G3:0)
.subckt carry4 p0 p1 p2 p3 g0 g1 g2 g3 gn0 gn1 gn2 gn3 c0 c1 c2 c3 c4n
* C1 = g0 + p0 c0
Xa1 p0 c0 t1a nand2
Xc1 gn0 t1a c1 nand2 wn=3.6u wp=3.6u

* C2 = g1 + p1 g0 + p1 p0 c0
Xa2 p1 g0 t2a nand2
Xb2 p1 p0 c0 t2b nand3
Xc2 gn1 t2a t2b c2 nand3 wn=5.4u wp=3.6u

* C3 = g2 + p2 g1 + p2 p1 g0 + p2 p1 p0 c0
Xa3 p2 g1 t3a nand2
Xb3 p2 p1 g0 t3b nand3
Xd3 p2 p1 p0 c0 t3c nand4
Xc3 gn2 t3a t3b t3c c3 nand4 wn=7.2u wp=3.6u

* G3:0 = g3 + p3 g2 + p3 p2 g1 + p3 p2 p1 g0
Xa4 p3 g2 t4a nand2
Xb4 p3 p2 g1 t4b nand3
Xd4 p3 p2 p1 g0 t4c nand4
Xg30 gn3 t4a t4b t4c g30 nand4 wn=3.6u wp=1.8u

* P3:0 = p3 p2 p1 p0
Xpn p3 p2 p1 p0 p30n nand4
Xpi p30n p30 inv wn=0.9u wp=1.8u

* C4' = NOT(P3:0 c0 + G3:0)
Xc4 p30 c0 g30 c4n aoi21 wn=3.6u wp=7.2u
.ends carry4

* ---------------- sum bit: S = p xor c  (TG mux on c, c' ; p selects) ----------------
.subckt sumbit p pn c s
Xcn c cn inv wn=0.9u wp=1.8u
* sx = p ? c : c'  (XNOR of p,c)
Xmx cn c p pn sx tgmux
Xo sx s inv wn=1.8u wp=3.6u
.ends sumbit

* ---------------- combinational 4-bit CLA core ----------------
.subckt cla4_core a0 a1 a2 a3 b0 b1 b2 b3 cin s0 s1 s2 s3 c4 c4n
* cin buffer (fan-out isolation)
Xcb1 cin cbn inv wn=0.9u wp=1.8u
Xcb2 cbn c0 inv wn=3.6u wp=7.2u

* P/G
Xpg0 a0 b0 p0 pn0 g0 gn0 pgbit
Xpg1 a1 b1 p1 pn1 g1 gn1 pgbit
Xpg2 a2 b2 p2 pn2 g2 gn2 pgbit
Xpg3 a3 b3 p3 pn3 g3 gn3 pgbit

* carries
Xcy p0 p1 p2 p3 g0 g1 g2 g3 gn0 gn1 gn2 gn3 c0 c1 c2 c3 c4n carry4

* un-gated C4
Xc4i c4n c4 inv wn=1.8u wp=3.6u

* sums
Xs0 p0 pn0 c0 s0 sumbit
Xs1 p1 pn1 c1 s1 sumbit
Xs2 p2 pn2 c2 s2 sumbit
Xs3 p3 pn3 c3 s3 sumbit
.ends cla4_core

* ---------------- master-slave TG D flip-flop, rising-edge ----------------
.subckt dff d clk q params: wqn=1.8u wqp=3.6u
Xk1 clk clkb inv wn=0.9u wp=1.8u
Xk2 clkb clkp inv wn=0.9u wp=1.8u

* master (transparent when clk=0)
Xt1 d m clkb clkp tg wn=0.9u wp=1.8u
Xi1 m mb inv wn=0.9u wp=1.8u
Xi2 mb mf inv wn=0.45u wp=0.9u
Xt2 mf m clkp clkb tg wn=0.45u wp=0.45u

* slave (transparent when clk=1)
Xt3 mb s clkp clkb tg wn=0.9u wp=1.8u
Xi3 s q inv wn={wqn} wp={wqp}
Xi4 q sf inv wn=0.45u wp=0.9u
Xt4 sf s clkb clkp tg wn=0.45u wp=0.45u
.ends dff

* ---------------- 20/10 lambda load inverter (output pin is left open) ----------------
.subckt loadinv a
Xl a lo inv wn=0.9u wp=1.8u
.ends loadinv

* ---------------- registered 4-bit CLA, exactly as Fig. 1(i) ----------------
.subckt cla4_reg a0 a1 a2 a3 b0 b1 b2 b3 cin clk sq0 sq1 sq2 sq3 coq
Xda0 a0 clk a0q dff
Xda1 a1 clk a1q dff
Xda2 a2 clk a2q dff
Xda3 a3 clk a3q dff
Xdb0 b0 clk b0q dff
Xdb1 b1 clk b1q dff
Xdb2 b2 clk b2q dff
Xdb3 b3 clk b3q dff
Xdc  cin clk cq dff

Xcore a0q a1q a2q a3q b0q b1q b2q b3q cq s0 s1 s2 s3 c4 c4n cla4_core

Xds0 s0 clk sq0 dff
Xds1 s1 clk sq1 dff
Xds2 s2 clk sq2 dff
Xds3 s3 clk sq3 dff
Xdco c4 clk coq dff

Xl0 sq0 loadinv
Xl1 sq1 loadinv
Xl2 sq2 loadinv
Xl3 sq3 loadinv
.ends cla4_reg

* ---------------- Part II : 8-bit adders (combinational cores) ----------------
* SIMD-reconfigurable: Cin1 = NOR2(C4', SIMD_MODE) = C4 * SIMD_MODE'
.subckt cla8_simd a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7 cin simd s0 s1 s2 s3 s4 s5 s6 s7 cout c4lo
Xlo a0 a1 a2 a3 b0 b1 b2 b3 cin s0 s1 s2 s3 c4lo c4lon cla4_core
Xgate c4lon simd cin1 nor2 wn=1.8u wp=7.2u
Xhi a4 a5 a6 a7 b4 b5 b6 b7 cin1 s4 s5 s6 s7 cout c4hin cla4_core
.ends cla8_simd

* Baseline: Cout0 wired directly to Cin1
.subckt cla8_base a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7 cin s0 s1 s2 s3 s4 s5 s6 s7 cout
Xlo a0 a1 a2 a3 b0 b1 b2 b3 cin s0 s1 s2 s3 c4lo c4lon cla4_core
Xhi a4 a5 a6 a7 b4 b5 b6 b7 c4lo s4 s5 s6 s7 cout c4hin cla4_core
.ends cla8_base
