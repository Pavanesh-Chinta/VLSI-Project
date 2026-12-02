// ---------------------------------------------------------------
// Part-III  Step 1 : behavioural 4-bit Carry Look-Ahead adder
// MUTANT M1: removed term (p[1] & p[0] & cin) from c2
// ---------------------------------------------------------------

// Combinational 4-bit CLA (expanded look-ahead equations, no ripple)
module cla4 (
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output [3:0] sum,
    output       cout
);
    wire [3:0] p = a ^ b;   // propagate
    wire [3:0] g = a & b;   // generate

    wire c1, c2, c3, c4;

    assign c1 = g[0] | (p[0] & cin);
    assign c2 = g[1] | (p[1] & g[0]);
    assign c3 = g[2] | (p[2] & g[1])
                     | (p[2] & p[1] & g[0])
                     | (p[2] & p[1] & p[0] & cin);
    assign c4 = g[3] | (p[3] & g[2])
                     | (p[3] & p[2] & g[1])
                     | (p[3] & p[2] & p[1] & g[0])
                     | (p[3] & p[2] & p[1] & p[0] & cin);

    assign sum  = p ^ {c3, c2, c1, cin};
    assign cout = c4;
endmodule

// Registered 4-bit CLA, as in Fig. 1(i):
//   input flip-flops (a, b, cin) -> cla4 -> output flip-flops (sum, cout)
// Inputs are captured at rising edge n, result appears at rising edge n+1.
module cla4_reg (
    input        clk,
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg  [3:0] a_q, b_q;
    reg        cin_q;
    wire [3:0] s_w;
    wire       c_w;

    always @(posedge clk) begin
        a_q   <= a;
        b_q   <= b;
        cin_q <= cin;
    end

    cla4 core (.a(a_q), .b(b_q), .cin(cin_q), .sum(s_w), .cout(c_w));

    always @(posedge clk) begin
        sum  <= s_w;
        cout <= c_w;
    end
endmodule
