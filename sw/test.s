    addi x20, x0, 0         # error counter
    addi x1, x0, 0          # sum = 0
    addi x2, x0, 1
    addi x3, x0, 11
loop:
    add  x1, x1, x2         # sum 1..10
    addi x2, x2, 1
    blt  x2, x3, loop
    sw   x1, 0(x0)
    lw   x4, 0(x0)
    addi x5, x0, -128
    sb   x5, 4(x0)
    lb   x6, 4(x0)
    lbu  x7, 4(x0)
    lui  x8, 0x8
    addi x8, x8, 1
    sh   x8, 10(x0)
    lh   x9, 10(x0)
    lhu  x10, 10(x0)
    srai x11, x5, 2
    srli x12, x5, 28
    slli x13, x1, 2
    sub  x14, x1, x3
    slt  x15, x5, x1
    sltu x16, x5, x1
    xor  x22, x1, x3
    and  x23, x1, x3
    or   x24, x1, x3
    addi x0, x0, 5          # must be ignored
    add  x25, x0, x0        # x25 = 0 if x0 is intact
    sll   x26, x1, x3
    srl   x27, x5, x3
    sra   x28, x5, x3
    slti  x29, x5, 0
    sltiu x30, x1, -1
    xori  x31, x1, 0xFF
    ori   x19, x1, 0x700
    andi  x2,  x1, 0x0F
call:
    jal  x17, func
    # x20 counts wrong branch decisions
    beq  x1, x1, b1
    addi x20, x20, 1
b1: bne  x1, x3, b2
    addi x20, x20, 1
b2: bge  x1, x3, b3
    addi x20, x20, 1
b3: bltu x1, x5, b4
    addi x20, x20, 1
b4: bgeu x5, x1, b5
    addi x20, x20, 1
b5: beq  x1, x3, bad
    bne  x1, x1, bad
    blt  x1, x5, bad
    bge  x5, x1, bad
    bltu x5, x1, bad
    bgeu x1, x5, bad
here:
    auipc x21, 0
    ecall
bad:
    addi x20, x20, 1
    ecall
func:
    addi x18, x0, 99
    jalr x0, 0(x17)
