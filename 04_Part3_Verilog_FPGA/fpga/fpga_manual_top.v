// Chinta Pavanesh, 2025102080, VLSI Design 2026
// Manual-switch FPGA wrapper adapted for 2-channel oscilloscope (Boolean Board, XC7S50)
// Needs cla4.v, cla8.v, and boolean_manual.xdc in the same Vivado project.
`timescale 1ns/1ps

module fpga_manual_top #(
    parameter [20:0] DB_MAX = 21'd1999999   // ~20 ms at 100 MHz (overridden in testbench)
)(
    input         clk,        // 100 MHz board clock (F14)
    input  [15:0] sw,         // sw[7:0] = A, sw[15:8] = B
    input  [3:0]  btn,        // btn[0]=Cin, btn[1]=SIMD_MODE, btn[2]=Sel, btn[3]=Reset
    output [15:0] led,        // led[7:0]=Sum, [8]=C0, [9]=C1, [12]=Cin, [13]=Mode, [14]=Sel
    output [3:0]  servo       // 2-ch scope: servo[0]=CH1 (Cout/Cout0), servo[1]=CH2 (S3/S7)
);

    // ---- Synchronize switches and buttons to 100 MHz clock ----
    reg [15:0] sw_m = 16'd0, sw_s = 16'd0;
    reg [3:0]  btn_m = 4'd0, btn_s = 4'd0;
    always @(posedge clk) begin
        sw_m  <= sw;
        sw_s  <= sw_m;
        btn_m <= btn;
        btn_s <= btn_m;
    end

    // ---- Debounce tick for push buttons ----
    reg [20:0] db_cnt = 21'd0;
    wire       db_tick = (db_cnt == DB_MAX);
    always @(posedge clk) begin
        if (db_tick) db_cnt <= 21'd0;
        else         db_cnt <= db_cnt + 21'd1;
    end

    reg [3:0] btn_db = 4'd0, btn_prev = 4'd0;
    reg       cin_r  = 1'b0;
    reg       mode_r = 1'b0;
    reg       sel_r  = 1'b0;  // 0 = 4-bit cla4_reg, 1 = 8-bit cla8_simd

    always @(posedge clk) begin
        if (db_tick) begin
            btn_prev <= btn_db;
            btn_db   <= btn_s;
            if (btn_db[3]) begin
                cin_r  <= 1'b0;
                mode_r <= 1'b0;
                sel_r  <= 1'b0;
            end else begin
                if (btn_db[0] && !btn_prev[0]) cin_r  <= ~cin_r;
                if (btn_db[1] && !btn_prev[1]) mode_r <= ~mode_r;
                if (btn_db[2] && !btn_prev[2]) sel_r  <= ~sel_r;
            end
        end
    end

    // ---- Instantiate Part I (4-bit CLA) and Part II (8-bit SIMD CLA) ----
    wire [3:0] sum4;
    wire       cout4;
    cla4_reg u4 (
        .clk  (clk),
        .a    (sw_s[3:0]),
        .b    (sw_s[11:8]),
        .cin  (cin_r),
        .sum  (sum4),
        .cout (cout4)
    );

    wire [7:0] sum8;
    wire       c0_8, c1_8;
    cla8_simd u8 (
        .clk       (clk),
        .a         (sw_s[7:0]),
        .b         (sw_s[15:8]),
        .cin       (cin_r),
        .simd_mode (mode_r),
        .sum       (sum8),
        .cout0     (c0_8),
        .cout1     (c1_8)
    );

    // ---- Output mux to LEDs and 2-channel oscilloscope header ----
    wire [7:0] out_sum = sel_r ? sum8 : {4'b0000, sum4};
    wire       out_c0  = sel_r ? c0_8 : cout4;
    wire       out_c1  = sel_r ? c1_8 : 1'b0;
    wire       out_msb = sel_r ? sum8[7] : sum4[3];

    assign led   = {1'b0, sel_r, mode_r, cin_r, 2'b00, out_c1, out_c0, out_sum};
    // S0 (CH1) = Cout/Cout0, S1 (CH2) = S3 (4-bit) or S7 (8-bit)
    // Optional extras: S2 = Cout1, S3 = Cin
    assign servo = {cin_r, out_c1, out_msb, out_c0};

endmodule