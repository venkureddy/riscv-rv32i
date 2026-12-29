// RV32I single-cycle core (memories are outside). ECALL or an unknown opcode halts it.
// FENCE, EBREAK and CSR instructions are not supported.
module cpu_core (
    input         clk, rst,
    output        halted,
    output        illegal_instr,
    output reg [31:0] pc,
    input      [31:0] instr,
    output            dmem_we,
    output     [2:0]  dmem_funct3,
    output     [31:0] dmem_addr, dmem_wdata,
    input      [31:0] load_data
);
    wire [31:0] imm, rs1_val, rs2_val, alu_y;
    wire reg_write, mem_read, mem_write, branch, jal, jalr, illegal;
    wire alu_b_imm, taken;
    wire [1:0] alu_a_sel, wb_sel;
    wire [3:0] alu_op;

    wire ecall = (instr == 32'h00000073);
    assign illegal_instr = illegal & ~ecall;
    assign halted = ecall | illegal;

    control u_ctl (.instr(instr), .reg_write(reg_write), .mem_read(mem_read),
        .mem_write(mem_write), .branch(branch), .jal(jal), .jalr(jalr),
        .illegal(illegal), .alu_b_imm(alu_b_imm), .alu_a_sel(alu_a_sel),
        .wb_sel(wb_sel), .alu_op(alu_op));

    imm_gen u_imm (.instr(instr), .imm(imm));

    wire [31:0] pc4 = pc + 32'd4;
    wire [31:0] wb  = (wb_sel == 2'd1) ? load_data :
                      (wb_sel == 2'd2) ? pc4 : alu_y;

    regfile u_rf (.clk(clk), .we(reg_write & ~rst),
        .rs1(instr[19:15]), .rs2(instr[24:20]), .rd(instr[11:7]),
        .wd(wb), .rd1(rs1_val), .rd2(rs2_val));

    wire [31:0] alu_a = (alu_a_sel == 2'd1) ? pc :
                        (alu_a_sel == 2'd2) ? 32'd0 : rs1_val;
    wire [31:0] alu_b = alu_b_imm ? imm : rs2_val;

    alu u_alu (.a(alu_a), .b(alu_b), .op(alu_op), .y(alu_y), .zero());

    branch_unit u_br (.a(rs1_val), .b(rs2_val), .funct3(instr[14:12]),
                      .taken(taken));

    assign dmem_we     = mem_write & ~rst;
    assign dmem_funct3 = instr[14:12];
    assign dmem_addr   = alu_y;
    assign dmem_wdata  = rs2_val;

    wire [31:0] next_pc = jalr                     ? {alu_y[31:1], 1'b0} :
                          (jal | (branch & taken)) ? pc + imm : pc4;

    always @(posedge clk)
        if (rst)          pc <= 32'd0;
        else if (!halted) pc <= next_pc;
endmodule
