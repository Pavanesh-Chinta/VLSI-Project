// Self-checking testbench for the SIMD 8-bit adder and the baseline 8-bit adder.
// Run: iverilog -o tb8 cla4.v cla8.v tb_cla8.v && vvp tb8 ; view: gtkwave tb_cla8.vcd
`timescale 1ns/1ps
module tb_cla8;
    // Student Identification Tag for VCD and GTKWave
    reg [8*40-1:0] id_tag;
    initial id_tag = "Chinta Pavanesh 2025102080";
    id_Chinta_Pavanesh_2025102080 id_Chinta_Pavanesh_2025102080();
    reg        clk = 0;
    reg  [7:0] a, b;
    reg        cin, mode;

    // combinational DUTs
    wire [7:0] s_simd;  wire c0_simd, c1_simd;
    wire [7:0] s_base;  wire c_base;
    cla8_simd_core dut_simd (.a(a), .b(b), .cin(cin), .simd_mode(mode),
                             .sum(s_simd), .cout0(c0_simd), .cout1(c1_simd));
    cla8_base_core dut_base (.a(a), .b(b), .cin(cin), .sum(s_base), .cout(c_base));

    // registered DUTs
    wire [7:0] rs_simd;  wire rc0_simd, rc1_simd;
    wire [7:0] rs_base;  wire rc_base;
    cla8_simd dut_rsimd (.clk(clk), .a(a), .b(b), .cin(cin), .simd_mode(mode),
                         .sum(rs_simd), .cout0(rc0_simd), .cout1(rc1_simd));
    cla8_base dut_rbase (.clk(clk), .a(a), .b(b), .cin(cin),
                         .sum(rs_base), .cout(rc_base));

    always #5 clk = ~clk;

    integer i, m, errors, nvec;
    reg [8:0] full;          // 8-bit result with carry
    reg [4:0] lo, hi;        // nibble results with carry
    reg [7:0] exp_sum;
    reg       exp_c0, exp_c1;

    // reference model
    task compute_expected;
        begin
            lo   = a[3:0] + b[3:0] + cin;
            full = a + b + cin;
            if (mode == 1'b0) begin           // 8-bit mode
                exp_sum = full[7:0];
                exp_c0  = lo[4];              // carry out of low nibble
                exp_c1  = full[8];
            end else begin                    // dual 4-bit mode, carry between nibbles = 0
                hi      = a[7:4] + b[7:4];
                exp_sum = {hi[3:0], lo[3:0]};
                exp_c0  = lo[4];
                exp_c1  = hi[4];
            end
        end
    endtask

    task check_comb;
        begin
            compute_expected;
            if ({c1_simd, c0_simd, s_simd} !== {exp_c1, exp_c0, exp_sum}) begin
                errors = errors + 1;
                $display("SIMD FAIL mode=%b a=%h b=%h cin=%b got c1=%b c0=%b s=%h exp c1=%b c0=%b s=%h",
                         mode, a, b, cin, c1_simd, c0_simd, s_simd, exp_c1, exp_c0, exp_sum);
            end
            if (mode == 1'b0) begin   // baseline only equals SIMD in 8-bit mode
                if ({c_base, s_base} !== full) begin
                    errors = errors + 1;
                    $display("BASE FAIL a=%h b=%h cin=%b got %b%h exp %b%h",
                             a, b, cin, c_base, s_base, full[8], full[7:0]);
                end
            end
        end
    endtask

    // one registered vector: apply, edge n captures inputs, edge n+1 captures result
    task check_reg;
        input [7:0] ta, tb;
        input       tcin, tmode;
        begin
            @(negedge clk);
            a = ta;  b = tb;  cin = tcin;  mode = tmode;
            compute_expected;
            @(posedge clk);
            @(posedge clk);
            #1;
            nvec = nvec + 1;
            if ({rc1_simd, rc0_simd, rs_simd} !== {exp_c1, exp_c0, exp_sum}) begin
                errors = errors + 1;
                $display("REG SIMD FAIL mode=%b a=%h b=%h cin=%b got c1=%b c0=%b s=%h exp c1=%b c0=%b s=%h",
                         mode, a, b, cin, rc1_simd, rc0_simd, rs_simd, exp_c1, exp_c0, exp_sum);
            end
            if (mode == 1'b0 && {rc_base, rs_base} !== full) begin
                errors = errors + 1;
                $display("REG BASE FAIL a=%h b=%h cin=%b got %b%h exp %b%h",
                         a, b, cin, rc_base, rs_base, full[8], full[7:0]);
            end
        end
    endtask

    initial begin
        $display("Chinta Pavanesh 2025102080");
        $display("Testbench: tb_cla8");
        $dumpfile("tb_cla8.vcd");
        $dumpvars(0, tb_cla8);
        errors = 0;  nvec = 0;
        a = 0; b = 0; cin = 0; mode = 0;

        // ---- Test 1: exhaustive combinational, both modes (2 x 131072 vectors) ----
        for (m = 0; m < 2; m = m + 1) begin
            mode = m[0];
            for (i = 0; i < 131072; i = i + 1) begin
                {a, b, cin} = i[16:0];
                #1;
                check_comb;
            end
        end
        $display("Test 1 exhaustive combinational (262144 vectors): errors so far = %0d", errors);

        // ---- Test 2: directed registered vectors, both modes ----
        // worst-case vector: A=FF, B=00, Cin 0->1
        check_reg(8'hFF, 8'h00, 1'b0, 1'b0);   // mode 0: FF
        check_reg(8'hFF, 8'h00, 1'b1, 1'b0);   // mode 0: 00, cout1=1 (carry crosses nibbles)
        check_reg(8'hFF, 8'h00, 1'b0, 1'b1);   // mode 1: FF
        check_reg(8'hFF, 8'h00, 1'b1, 1'b1);   // mode 1: low nibble 0 + cout0=1, high nibble stays F (carry blocked)
        // nibble-boundary carry: 0F + 01
        check_reg(8'h0F, 8'h01, 1'b0, 1'b0);   // mode 0: 10 (carry crosses)
        check_reg(8'h0F, 8'h01, 1'b0, 1'b1);   // mode 1: 00, cout0=1, high stays 0
        // both nibbles overflow
        check_reg(8'hFF, 8'hFF, 1'b1, 1'b0);
        check_reg(8'hFF, 8'hFF, 1'b1, 1'b1);
        check_reg(8'h00, 8'h00, 1'b0, 1'b0);
        check_reg(8'h00, 8'h00, 1'b0, 1'b1);
        $display("Test 2 directed registered vectors done: errors so far = %0d", errors);

        // ---- Test 3: random registered vectors, both modes ----
        for (i = 0; i < 2000; i = i + 1)
            check_reg($random, $random, $random, $random);
        $display("Test 3 random registered vectors done");

        $display("Registered vectors applied = %0d, total errors = %0d", nvec, errors);
        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL");
        $finish;
    end
endmodule

// Empty module to create a readable scope in the GTKWave signal tree
module id_Chinta_Pavanesh_2025102080;
    wire present = 1'b1;
endmodule
