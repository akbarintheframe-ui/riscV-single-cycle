`timescale 1ns/1ps
// ============================================================
// Full CPU testbench
// Runs program.hex (sum of 1..10 + memory/ALU/jump/branch tests)
// and checks final register and memory values.
// ============================================================
module cpu_tb;
    reg clk = 0, rst = 1;
    integer errors = 0, cycle;

    riscv_cpu #(.MEM_FILE("D:/study/ENGG/Sem 5/dsd/program.hex")) dut (.clk(clk), .rst(rst));

    always #5 clk = ~clk;   // 100 MHz

    // Print every instruction as it executes
    always @(posedge clk) if (!rst)
        $display("PC=%3d  instr=%h  x1=%0d x2=%0d", dut.pc, dut.inst,
                 dut.rf.regs[1], dut.rf.regs[2]);

    task expect_reg(input [4:0] r, input [31:0] v);
        if (dut.rf.regs[r] !== v) begin
            errors = errors + 1;
            $display("FAIL x%0d = %0d, expected %0d", r, dut.rf.regs[r], v);
        end else $display("PASS x%0d = %0d", r, v);
    endtask

    initial begin
        repeat (2) @(posedge clk);
        #1 rst = 0;
        repeat (60) @(posedge clk);     // plenty of cycles; program halts itself
        #1;
        $display("---------------- RESULTS ----------------");
        expect_reg(1, 55);    // sum 1..10
        expect_reg(2, 11);    // loop counter
        expect_reg(4, 55);    // loaded back from memory
        expect_reg(5, 52);    // jal return address
        expect_reg(6, 0);     // skipped instruction
        expect_reg(7, 44);    // sub
        expect_reg(8, 1);     // slt
        expect_reg(9, 3);     // and
        expect_reg(10, 63);   // or
        if (dut.dmem.mem[0] !== 55) begin
            errors = errors + 1; $display("FAIL mem[0] = %0d", dut.dmem.mem[0]);
        end else $display("PASS mem[0] = 55");
        $display("==========================================");
        if (errors == 0) $display("CPU: ALL CHECKS PASSED - program ran correctly");
        else             $display("CPU: %0d CHECKS FAILED", errors);
        $display("==========================================");
        $finish;
    end
endmodule