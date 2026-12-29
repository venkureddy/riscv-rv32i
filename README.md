# RV32I Single-Cycle Processor in Verilog

A single-cycle RISC-V processor core, verified in simulation.

## Modules (`rtl/`)
`cpu` (top, with memories), `cpu_core`, `control`, `imm_gen`, `regfile`, `alu`, `branch_unit`, `dmem`

## Run
`make all` (Icarus Verilog). The program in `sw/test.s` is pre-assembled in `sw/program.hex`.

## Datapath
```mermaid
flowchart LR
    PC --> IMEM[Instruction memory]
    IMEM --> CTRL[Control]
    IMEM --> IMM[Immediate generator]
    IMEM --> RF[Register file]
    RF --> ALU
    IMM --> ALU
    RF --> BR[Branch unit]
    ALU --> DMEM[Data memory]
    ALU --> WB{Write-back}
    DMEM --> WB
    WB --> RF
    BR --> NPC[Next PC logic]
    CTRL --> NPC
    NPC --> PC
```

## Verification (simulation)
| Test | Result |
|---|---|
| ALU testbench | 12 passed, 0 failed |
| Decoder testbench | 12 cases passed, 0 failed |
| Register file testbench | Passed |
| CPU test program | 30 checks passed, 0 failed, 79 cycles |

The program exercises 37 RV32I instructions at least once:
- R-type: add, sub, sll, slt, sltu, xor, srl, sra, or, and
- I-type: addi, slti, sltiu, xori, ori, andi, slli, srli, srai
- Loads and stores: lb, lh, lw, lbu, lhu, sb, sh, sw
- Branches and jumps: beq, bne, blt, bge, bltu, bgeu, jal, jalr
- Upper immediate: lui, auipc

ECALL is used only to halt. This is not exhaustive or compliance testing.

## Synthesis (Yosys 0.33, core only, generic gates)
| Item | Count |
|---|---|
| Total cells | 5,604 |
| Flip-flops | 1,024 (992 register file, 32 PC) |
| Combinational cells | 4,580 |
| of which multiplexers | 2,421 |

Yosys reported 0 check problems. Memories are excluded. No timing analysis or FPGA testing. Run `make synth`; the log is `results/yosys.log`.

## Limitations
No FENCE, EBREAK or CSR instructions; aligned accesses only; invalid funct fields are not flagged; no pipeline; not tested on an FPGA. Not every instruction is covered by the test program, and the official RISC-V tests have not been run.

## Acknowledgement
Initial code written with help from Claude (AI assistant).
