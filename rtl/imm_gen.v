`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// ============================================================
// Immediate Generator
// Pulls the constant out of the instruction and sign-extends it
// to 32 bits. Each instruction format stores its bits differently.
// ============================================================
module imm_gen (
    input  wire [31:0] inst,
    output reg  [31:0] imm
);
    wire [6:0] opcode = inst[6:0];

    always @(*) begin
        case (opcode)
            // I-type: addi, lw ...         imm = instr[31:20]
            7'b0010011,
            7'b0000011: imm = {{20{inst[31]}}, inst[31:20]};

            // S-type: sw                   imm split in two pieces
            7'b0100011: imm = {{20{inst[31]}}, inst[31:25], inst[11:7]};

            // B-type: beq, bne             bits scrambled, last bit always 0
            7'b1100011: imm = {{19{inst[31]}}, inst[31], inst[7],
                               inst[30:25], inst[11:8], 1'b0};

            // J-type: jal                  bits scrambled, last bit always 0
            7'b1101111: imm = {{11{inst[31]}}, inst[31], inst[19:12],
                               inst[20], inst[30:21], 1'b0};

            default:    imm = 32'd0;      // R-type has no immediate
        endcase
    end
endmodule