`timescale 1ns / 1ps


module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    alu dut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    initial begin
        a = 32'd10; b = 32'd20; alu_ctrl = 4'd0; #10; // ADD: 30
        a = 32'd5;  b = 32'd5;  alu_ctrl = 4'd1; #10; // SUB: 0, zero=1
        a = 32'h0000F0F0; b = 32'h00000FF0; alu_ctrl = 4'd2; #10; // AND: 0x00F0
        a = 32'h0000F000; b = 32'h0000000F; alu_ctrl = 4'd3; #10; // OR:  0xF00F
        a = 32'h0000FF00; b = 32'h00000FF0; alu_ctrl = 4'd4; #10; // XOR: 0xF0F0
        a = 32'hFFFFFFFF; b = 32'd1;        alu_ctrl = 4'd5; #10; // SLT: 1 (-1 < 1)
        a = 32'd1;        b = 32'd4;        alu_ctrl = 4'd6; #10; // SLL: 16
        a = 32'd16;       b = 32'd2;        alu_ctrl = 4'd7; #10; // SRL: 4

        #10;
        $finish;
    end
endmodule