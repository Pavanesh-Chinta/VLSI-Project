// Chinta Pavanesh, 2025102080, VLSI Design 2026
// Self-checking Vivado testbench for fpga_manual_top.v
`timescale 1ns/1ps

module tb_fpga_manual_top;
    // Student Identification Tag
    reg [8*40-1:0] id_tag;
    initial id_tag = "Chinta Pavanesh 2025102080";
    id_Chinta_Pavanesh_2025102080 id_Chinta_Pavanesh_2025102080();

    reg         clk = 1'b0;
    reg  [15:0] sw  = 16'h0000;
    reg  [3:0]  btn = 4'b0000;
    wire [15:0] led;
    wire [3:0]  servo;

    // Override DB_MAX=4 for fast simulation (hardware default is 1,999,999)
    fpga_manual_top #(.DB_MAX(21'd4)) dut (
        .clk   (clk),
        .sw    (sw),
        .btn   (btn),
        .led   (led),
        .servo (servo)
    );

    always #5 clk = ~clk;   // 100 MHz clock (10 ns period)

    integer errors = 0;

    task press_btn;
        input [1:0] b;
        begin
            btn[b] = 1'b1;
            #150;
            btn[b] = 1'b0;
            #150;
        end
    endtask

    task check_led;
        input [9:0]   exp_out;   // {cout1, cout0, sum[7:0]}
        input [127:0] label;
        begin
            #100;
            if (led[9:0] !== exp_out) begin
                errors = errors + 1;
                $display("FAIL [%0s]: got c1=%b c0=%b sum=%h | exp c1=%b c0=%b sum=%h",
                         label, led[9], led[8], led[7:0], exp_out[9], exp_out[8], exp_out[7:0]);
            end else begin
                $display("PASS [%0s]: c1=%b c0=%b sum=%h (sel=%b mode=%b cin=%b)",
                         label, led[9], led[8], led[7:0], led[14], led[13], led[12]);
            end
        end
    endtask

    initial begin
        $display("Chinta Pavanesh 2025102080");
        $display("Testbench: tb_fpga_manual_top");

        // Reset controls
        press_btn(3);

        // ---- Test 1: 4-bit cla4_reg critical path (A=F, B=0, Cin 0->1) ----
        sw = {8'h00, 8'h0F};
        check_led({1'b0, 1'b0, 8'h0F}, "4-bit Cin=0");
        press_btn(0);   // toggle Cin -> 1
        check_led({1'b0, 1'b1, 8'h00}, "4-bit Cin=1");

        // ---- Test 2: 8-bit cla8_simd Mode 0 (A=FF, B=00, Cin=1) ----
        press_btn(2);   // toggle Sel -> 1 (8-bit SIMD)
        sw = {8'h00, 8'hFF};
        check_led({1'b1, 1'b1, 8'h00}, "8-bit Mode 0");

        // ---- Test 3: Dual 4-bit cla8_simd Mode 1 (carry blocked) ----
        press_btn(1);   // toggle SIMD_MODE -> 1
        check_led({1'b0, 1'b1, 8'hF0}, "8-bit Mode 1");

        // ---- Test 4: Reset button ----
        press_btn(3);
        #50;
        if (led[14:12] !== 3'b000) begin
            errors = errors + 1;
            $display("FAIL [Reset]: led[14:12] = %b (expect 000)", led[14:12]);
        end else begin
            $display("PASS [Reset]: controls cleared");
        end

        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL (%0d errors)", errors);
        $finish;
    end
endmodule

module id_Chinta_Pavanesh_2025102080;
    wire present = 1'b1;
endmodule