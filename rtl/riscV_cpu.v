`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// ============================================================
// Single-Cycle RISC-V CPU (RV32I subset) - TOP LEVEL
// Wires together: PC, instruction memory, control unit, register
// file, immediate generator, ALU and data memory.
// Supported: add sub and or xor slt sll srl, addi andi ori xori
//            slti slli srli, lw, sw, beq, bne, jal
// ============================================================
module riscv_cpu #(parameter MEM_FILE = "D:/study/ENGG/Sem 5/dsd/program.hex") (
    input wire clk,
    input wire rst
);
    // ---------------- FETCH ---------------
    reg  [31:0] pc;
    wire [31:0] pc_next, pc_plus4, pc_target;
    wire [31:0] inst;

    inst_mem #(.MEM_FILE(MEM_FILE)) imem (.addr(pc), .inst(inst));

    // ---------------- DECODE ----------------
    wire        reg_write, alu_src, mem_write, branch, jump;
    wire [1:0]  result_src;
    wire [3:0]  alu_ctrl;
    wire [31:0] rd1, rd2, imm, result;

    control cu (
        .opcode(inst[6:0]), .funct3(inst[14:12]), .funct7_5(inst[30]),
        .reg_write(reg_write), .alu_src(alu_src), .mem_write(mem_write),
        .result_src(result_src), .branch(branch), .jump(jump), .alu_ctrl(alu_ctrl)
    );

    regfile rf (
        .clk(clk), .we(reg_write),
        .rs1(inst[19:15]), .rs2(inst[24:20]), .rd(inst[11:7]),
        .wd(result), .rd1(rd1), .rd2(rd2)
    );

    imm_gen ig (.inst(inst), .imm(imm));

    // ---------------- EXECUTE ----------------
    wire [31:0] alu_b = alu_src ? imm : rd2;          // MUX: register or immediate
    wire [31:0] alu_result;
    wire        zero;

    alu alu_unit (.a(rd1), .b(alu_b), .alu_ctrl(alu_ctrl),
                  .result(alu_result), .zero(zero));

    // ---------------- MEMORY ----------------
    wire [31:0] read_data;

    data_mem dmem (.clk(clk), .we(mem_write), .addr(alu_result),
                   .wd(rd2), .rd(read_data));

    // ---------------- WRITE BACK ----------------
    // MUX: which value goes into register rd
    assign result = (result_src == 2'b01) ? read_data :   // lw
                    (result_src == 2'b10) ? pc_plus4  :   // jal (return address)
                                            alu_result;   // everything else

    // ---------------- NEXT PC ----------------
    assign pc_plus4  = pc + 32'd4;
    assign pc_target = pc + imm;                          // branch / jal target

    // beq (funct3=000) branches when equal, bne (funct3=001) when not equal
    wire branch_taken = branch & ((inst[14:12] == 3'b000) ? zero : ~zero);

    assign pc_next = (jump | branch_taken) ? pc_target : pc_plus4;

    always @(posedge clk) begin
        if (rst) pc <= 32'd0;
        else     pc <= pc_next;
    end
endmodule
