`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// ============================================================
// Data Memory - RAM used by lw / sw
// 64 words x 32 bits. Read is combinational, write is on clock edge
// (same idea as the register file).
// ============================================================
module data_mem (
    input  wire        clk,
    input  wire        we,         // write enable (sw)
    input  wire [31:0] addr,       // byte address from the ALU
    input  wire [31:0] wd,         // data to store (from rs2)
    output wire [31:0] rd          // data loaded (for lw)
);
    reg [31:0] mem [0:63];

    integer i;
    initial for (i = 0; i < 64; i = i + 1) mem[i] = 32'd0;

    assign rd = mem[addr[7:2]];               // word address = byte addr / 4

    always @(posedge clk)
        if (we) mem[addr[7:2]] <= wd;
endmodule