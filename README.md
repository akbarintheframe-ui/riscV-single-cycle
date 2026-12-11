# Single-Cycle RISC-V Processor (RV32I subset)

A 32-bit single-cycle RISC-V CPU written in Verilog and verified in Xilinx Vivado.
Every instruction completes in one clock cycle: fetch → decode → execute → memory → write-back.

## Supported instructions
| Type | Instructions |
|------|--------------|
| R-type | add, sub, and, or, xor, slt, sll, srl |
| I-type | addi, andi, ori, xori, slti, slli, srli |
| Memory | lw, sw |
| Branch / Jump | beq, bne, jal |

## Architecture
![Datapath](docs/datapath.png)

| Module | File | Role |
|--------|------|------|
| Top level | `rtl/riscV_cpu.v` | PC, datapath wiring, operand / write-back / next-PC muxes |
| Instruction memory | `rtl/inst_mem.v` | 64-word program ROM, loaded from a hex file |
| Control unit | `rtl/control.v` | Decodes opcode/funct fields into control signals |
| Register file | `rtl/reg32bit.v` | 32 × 32-bit, 2 read ports, 1 write port, x0 = 0 |
| Immediate generator | `rtl/imm_gen.v` | Extracts and sign-extends I/S/B/J immediates |
| ALU | `rtl/alu.v` | add, sub, and, or, xor, slt, sll, srl + zero flag |
| Data memory | `rtl/data_mem.v` | 64-word RAM for lw/sw |

## Verification
- **Unit tests:** self-checking testbenches for the ALU (2,000+ randomized tests), register file, and decode stage.
- **Integration test:** `programs/program.s` runs on the full CPU: sums 1–10 in a loop, stores and reloads the result, runs ALU ops, and uses `jal` to skip an instruction. The testbench checks final register and memory values automatically.

![Simulation result](docs/console_pass.png)
![Waveform](docs/waveform.png)

## How to run (Vivado)
1. Add all files in `rtl/` as design sources and `tb/` + `programs/program.hex` as simulation sources.
2. Set the hex file path in `tb/cpu_tb.v`.
3. Set `cpu_tb` as top → Run Behavioral Simulation → `run all`.
4. Expected output: `CPU: ALL CHECKS PASSED`.

## Next steps
- Extend to a 5-stage pipeline (IF/ID/EX/MEM/WB) with forwarding and hazard detection.
