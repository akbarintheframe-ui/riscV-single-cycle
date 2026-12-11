`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns/1ps

module decode_tb;
    reg  [31:0] pc;
    wire [31:0] inst, imm;
    wire        reg_write, alu_src, mem_write, branch, jump;
    wire [1:0]  result_src;
    wire [3:0]  alu_ctrl;

    instr_mem #(.MEM_FILE("D:/study/ENGG/Sem 5/dsd/decode_test.hex")) imem (
        .addr(pc),
        .inst(inst)
    );

    imm_gen ig (
        .inst(inst),
        .imm(imm)
    );

    control cu (
        .opcode(inst[6:0]),
        .funct3(inst[14:12]),
        .funct7_5(inst[30]),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_write(mem_write),
        .result_src(result_src),
        .branch(branch),
        .jump(jump),
        .alu_ctrl(alu_ctrl)
    );

    initial begin
        pc = 32'd0;  #10; // add  x3, x1, x2
        pc = 32'd4;  #10; // sub  x3, x1, x2
        pc = 32'd8;  #10; // and  x3, x1, x2
        pc = 32'd12; #10; // or   x3, x1, x2
        pc = 32'd16; #10; // slt  x3, x1, x2
        pc = 32'd20; #10; // addi x1, x0, -5
        pc = 32'd24; #10; // lw   x4, 8(x2)
        pc = 32'd28; #10; // sw   x4, -12(x3)
        pc = 32'd32; #10; // beq  x1, x2, -16
        pc = 32'd36; #10; // bne  x1, x2, 24
        pc = 32'd40; #10; // jal  x1, 2048

        #10;
        $finish;
    end
endmodule
