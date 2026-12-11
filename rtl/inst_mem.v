`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// ============================================================
// Instruction Memory - holds the program (read-only, like ROM)
// 64 words x 32 bits. Program is loaded from a hex file.
// ============================================================
module inst_mem #(parameter MEM_FILE = "D:/study/ENGG/Sem 5/dsd/program.hex") (
    input  wire [31:0] addr,      // byte address from the PC
    output wire [31:0] inst     // instruction at that address
);
    reg [31:0] mem [0:63];

    initial $readmemh(MEM_FILE, mem);

    // Each instruction is 4 bytes, so word index = addr / 4 = addr[7:2]
    assign inst = mem[addr[7:2]];
endmodule 
