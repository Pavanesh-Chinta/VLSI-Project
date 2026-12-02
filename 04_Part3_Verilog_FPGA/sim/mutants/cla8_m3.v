// ---------------------------------------------------------------
// Part-III  Step 1 : SIMD-reconfigurable 8-bit adder (+ baseline)
// MUTANT M3: in cla8_base_core connect cla1 cin to 1'b0 instead of c_mid
// Needs cla4.v
// ---------------------------------------------------------------

// Combinational SIMD adder built from two cla4 instances.
//   simd_mode = 0 : one 8-bit adder, cout of CLA0 feeds cin of CLA1
//   simd_mode = 1 : two independent 4-bit adders, inter-block carry forced to 0
// cout0 = carry out of low nibble, cout1 = carry out of high nibble.
module cla8_simd_core (
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    input        simd_mode,
    output [7:0] sum,
    output       cout0,
    output       cout1
);
    wire c_mid;   // carry-gating cell
    assign c_mid = cout0 & ~simd_mode;

    cla4 cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin),   .sum(sum[3:0]), .cout(cout0));
    cla4 cla1 (.a(a[7:4]), .b(b[7:4]), .cin(c_mid), .sum(sum[7:4]), .cout(cout1));
endmodule

// Baseline 8-bit CLA: cout of CLA0 connects directly to cin of CLA1.
module cla8_base_core (
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    output [7:0] sum,
    output       cout
);
    wire c_mid;
    cla4 cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin),   .sum(sum[3:0]), .cout(c_mid));
    cla4 cla1 (.a(a[7:4]), .b(b[7:4]), .cin(1'b0), .sum(sum[7:4]), .cout(cout));
endmodule

// Registered SIMD adder (inputs and outputs in flip-flops, one clock).
// simd_mode is registered with the data so it changes in step with it.
module cla8_simd (
    input        clk,
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    input        simd_mode,
    output reg [7:0] sum,
    output reg       cout0,
    output reg       cout1
);
    reg  [7:0] a_q, b_q;
    reg        cin_q, mode_q;
    wire [7:0] s_w;
    wire       c0_w, c1_w;

    always @(posedge clk) begin
        a_q <= a;  b_q <= b;  cin_q <= cin;  mode_q <= simd_mode;
    end

    cla8_simd_core core (.a(a_q), .b(b_q), .cin(cin_q), .simd_mode(mode_q),
                         .sum(s_w), .cout0(c0_w), .cout1(c1_w));

    always @(posedge clk) begin
        sum <= s_w;  cout0 <= c0_w;  cout1 <= c1_w;
    end
endmodule

// Registered baseline 8-bit adder
module cla8_base (
    input        clk,
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    output reg [7:0] sum,
    output reg       cout
);
    reg  [7:0] a_q, b_q;
    reg        cin_q;
    wire [7:0] s_w;
    wire       c_w;

    always @(posedge clk) begin
        a_q <= a;  b_q <= b;  cin_q <= cin;
    end

    cla8_base_core core (.a(a_q), .b(b_q), .cin(cin_q), .sum(s_w), .cout(c_w));

    always @(posedge clk) begin
        sum <= s_w;  cout <= c_w;
    end
endmodule
