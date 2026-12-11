`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns/1ps

module reg32bit_tb;
    reg         clk;
    reg         we;
    reg  [4:0]  rs1, rs2, rd;
    reg  [31:0] wd;
    wire [31:0] rd1, rd2;

    // Instantiate the Device Under Test (DUT)
    regfile dut (
        .clk(clk),
        .we(we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    // 10ns clock period (toggles every 5ns)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Initialize inputs
        we  = 0;
        rd  = 0;
        wd  = 0;
        rs1 = 0;
        rs2 = 0;

        // 1. Write 100 to x1 and 200 to x2 on rising clock edges
        @(negedge clk);
        we = 1; rd = 5'd1; wd = 32'd100;
        @(posedge clk);
        @(negedge clk);
        we = 1; rd = 5'd2; wd = 32'd200;
        @(posedge clk);
        @(negedge clk);
        we = 0;

        // 2. Read x1 and x2 together (combinational output updates right away)
        rs1 = 5'd1; rs2 = 5'd2;
        #1;
        $display("Test 1 (Read x1, x2): rd1=%0d (exp 100), rd2=%0d (exp 200)", rd1, rd2);

        // 3. Try writing to x0 (must stay 0)
        @(negedge clk);
        we = 1; rd = 5'd0; wd = 32'hDEADBEEF;
        @(posedge clk);
        @(negedge clk);
        we = 0;
        rs1 = 5'd0;
        #1;
        $display("Test 2 (Write to x0): rd1=%0d (exp 0)", rd1);

        // 4. Try writing to x3 with we = 0 (must be ignored)
        @(negedge clk);
        we = 0; rd = 5'd3; wd = 32'd999;
        @(posedge clk);
        rs1 = 5'd3;
        #1;
        $display("Test 3 (Write with we=0): rd1=%0d (exp 0)", rd1);

        // 5. Read same register on both ports at once
        rs1 = 5'd1; rs2 = 5'd1;
        #1;
        $display("Test 4 (Dual read x1): rd1=%0d, rd2=%0d", rd1, rd2);

        #10;
        $finish;
    end
endmodule
