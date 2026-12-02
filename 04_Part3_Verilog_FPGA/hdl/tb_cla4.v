// Self-checking testbench for cla4 (combinational) and cla4_reg (registered).
// Run: iverilog -o tb4 cla4.v tb_cla4.v && vvp tb4 ; view: gtkwave tb_cla4.vcd
`timescale 1ns/1ps
module tb_cla4;
    // Student Identification Tag for VCD and GTKWave
    reg [8*40-1:0] id_tag;
    initial id_tag = "Chinta Pavanesh 2025102080";
    id_Chinta_Pavanesh_2025102080 id_Chinta_Pavanesh_2025102080();
    reg        clk = 0;
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] sum_c;  wire cout_c;     // combinational DUT
    wire [3:0] sum_r;  wire cout_r;     // registered DUT

    cla4     dut_c (.a(a), .b(b), .cin(cin), .sum(sum_c), .cout(cout_c));
    cla4_reg dut_r (.clk(clk), .a(a), .b(b), .cin(cin), .sum(sum_r), .cout(cout_r));

    always #5 clk = ~clk;   // 10 ns period

    integer i, errors_c, errors_r;
    reg [4:0] exp;

    initial begin
        $display("Chinta Pavanesh 2025102080");
        $display("Testbench: tb_cla4");
        $dumpfile("tb_cla4.vcd");
        $dumpvars(0, tb_cla4);
        errors_c = 0;  errors_r = 0;

        // ---- Test 1: exhaustive, all 512 (A,B,Cin) combinations ----
        for (i = 0; i < 512; i = i + 1) begin
            @(negedge clk);
            {a, b, cin} = i[8:0];
            exp = a + b + cin;
            #1;
            if ({cout_c, sum_c} !== exp) begin           // combinational check
                errors_c = errors_c + 1;
                $display("COMB FAIL a=%h b=%h cin=%b got=%b%h exp=%b%h",
                         a, b, cin, cout_c, sum_c, exp[4], exp[3:0]);
            end
            @(posedge clk);    // edge n   : input flip-flops capture
            @(posedge clk);    // edge n+1 : output flip-flops capture result
            #1;
            if ({cout_r, sum_r} !== exp) begin           // registered check
                errors_r = errors_r + 1;
                $display("REG  FAIL a=%h b=%h cin=%b got=%b%h exp=%b%h",
                         a, b, cin, cout_r, sum_r, exp[4], exp[3:0]);
            end
        end
        $display("Exhaustive test : comb errors = %0d, registered errors = %0d (512 vectors)",
                 errors_c, errors_r);

        // ---- Test 2: critical-path vector  A=1111, B=0000, Cin 0 -> 1 ----
        @(negedge clk);  a = 4'b1111;  b = 4'b0000;  cin = 1'b0;
        @(posedge clk);  @(posedge clk);  #1;
        $display("Critical vector, Cin=0 : sum=%b cout=%b (expect 1111, 0)", sum_r, cout_r);
        @(negedge clk);  cin = 1'b1;
        @(posedge clk);  @(posedge clk);  #1;
        $display("Critical vector, Cin=1 : sum=%b cout=%b (expect 0000, 1)", sum_r, cout_r);
        if (sum_r !== 4'b0000 || cout_r !== 1'b1) errors_r = errors_r + 1;

        if (errors_c == 0 && errors_r == 0) $display("RESULT: PASS");
        else                                $display("RESULT: FAIL");
        $finish;
    end
endmodule

// Empty module to create a readable scope in the GTKWave signal tree
module id_Chinta_Pavanesh_2025102080;
    wire present = 1'b1;
endmodule
