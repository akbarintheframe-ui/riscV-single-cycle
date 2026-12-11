# Test program: sum of 1..10, then memory, ALU, jump and branch tests
# addr  machine    assembly             comment
#   0   00000093   addi x1, x0, 0       # sum = 0
#   4   00100113   addi x2, x0, 1       # i = 1
#   8   00b00193   addi x3, x0, 11      # limit = 11
#  12   002080b3   add  x1, x1, x2      # loop: sum = sum + i
#  16   00110113   addi x2, x2, 1       # i = i + 1
#  20   fe311ce3   bne  x2, x3, -8      # if i != 11, go back to loop
#  24   00102023   sw   x1, 0(x0)       # memory[0] = sum (55)
#  28   00002203   lw   x4, 0(x0)       # x4 = memory[0]
#  32   403203b3   sub  x7, x4, x3      # x7 = 55 - 11 = 44
#  36   0041a433   slt  x8, x3, x4      # x8 = (11 < 55) = 1
#  40   003274b3   and  x9, x4, x3      # x9 = 55 & 11 = 3
#  44   00326533   or   x10, x4, x3     # x10 = 55 | 11 = 63
#  48   008002ef   jal  x5, 8           # x5 = return addr (52), jump over next
#  52   06300313   addi x6, x0, 99      # SKIPPED by jal, x6 stays 0
#  56   00000063   beq  x0, x0, 0       # done: loop here forever (halt)
