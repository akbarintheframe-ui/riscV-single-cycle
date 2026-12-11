`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////


// ============================================================
// Control Unit - decodes instruction fields into control signals
// ============================================================
module control (
    input  wire [6:0] opcode,     // instr[6:0]   : instruction format/type
    input  wire [2:0] funct3,     // instr[14:12] : operation within type
    input  wire       funct7_5,   // instr[30]    : 1 for sub in R-type add/sub
    output reg        reg_write,  // 1 = write result to register rd
    output reg        alu_src,    // 0 = ALU B from rd2, 1 = from immediate
    output reg        mem_write,  // 1 = write rd2 to data memory
    output reg  [1:0] result_src, // 00 = ALU, 01 = memory, 10 = PC+4
    output reg        branch,     // 1 = beq
    output reg        jump,       // 1 = jal
    output reg  [3:0] alu_ctrl    // operation code for alu.v
);
    localparam R_TYPE = 7'b0110011,
               I_ALU  = 7'b0010011,
               LOAD   = 7'b0000011,
               STORE  = 7'b0100011,
               BRANCH = 7'b1100011,
               JAL    = 7'b1101111;

    localparam ALU_ADD = 4'b0000, ALU_SUB = 4'b0001, ALU_AND = 4'b0010,
               ALU_OR  = 4'b0011, ALU_XOR = 4'b0100, ALU_SLT = 4'b0101,
               ALU_SLL = 4'b0110, ALU_SRL = 4'b0111;

    always @(*) begin
        // Safe defaults
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        mem_write  = 1'b0;
        result_src = 2'b00;
        branch     = 1'b0;
        jump       = 1'b0;
        alu_ctrl   = ALU_ADD;

        case (opcode)
            R_TYPE, I_ALU: begin
                reg_write = 1'b1;
                alu_src   = (opcode == I_ALU);
                case (funct3)
                    3'b000:  alu_ctrl = (opcode == R_TYPE && funct7_5) ? ALU_SUB : ALU_ADD;
                    3'b111:  alu_ctrl = ALU_AND;
                    3'b110:  alu_ctrl = ALU_OR;
                    3'b100:  alu_ctrl = ALU_XOR;
                    3'b010:  alu_ctrl = ALU_SLT;
                    3'b001:  alu_ctrl = ALU_SLL;
                    3'b101:  alu_ctrl = ALU_SRL;
                    default: alu_ctrl = ALU_ADD;
                endcase
            end
            LOAD: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                result_src = 2'b01;
            end
            STORE: begin
                alu_src   = 1'b1;
                mem_write = 1'b1;
            end
            BRANCH: begin
                branch   = 1'b1;
                alu_ctrl = ALU_SUB;
            end
            JAL: begin
                reg_write  = 1'b1;
                jump       = 1'b1;
                result_src = 2'b10;
            end
            default: ;
        endcase
    end
endmodule