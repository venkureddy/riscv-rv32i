`timescale 1ns/1ps
// Tests imm_gen and control using hand-encoded instructions
module tb_decode;
    reg  [31:0] instr;
    wire [31:0] imm;
    wire reg_write, mem_read, mem_write, branch, jal, jalr, illegal, alu_b_imm;
    wire [1:0] alu_a_sel, wb_sel;
    wire [3:0] alu_op;
    integer errors = 0;

    imm_gen u_imm (.instr(instr), .imm(imm));
    control u_ctl (.instr(instr), .reg_write(reg_write), .mem_read(mem_read),
        .mem_write(mem_write), .branch(branch), .jal(jal), .jalr(jalr),
        .illegal(illegal), .alu_b_imm(alu_b_imm), .alu_a_sel(alu_a_sel),
        .wb_sel(wb_sel), .alu_op(alu_op));

    // flags = {reg_write, mem_read, mem_write, branch, jal, jalr, illegal, alu_b_imm}
    task check(input [31:0] i, e_imm, input [7:0] e_flags,
               input [1:0] e_a, e_wb, input [3:0] e_op);
        reg [7:0] flags;
        begin
            instr = i; #1;
            flags = {reg_write, mem_read, mem_write, branch,
                     jal, jalr, illegal, alu_b_imm};
            if (imm !== e_imm || flags !== e_flags || alu_a_sel !== e_a ||
                wb_sel !== e_wb || alu_op !== e_op) begin
                errors = errors + 1;
                $display("FAIL instr=%h imm=%h flags=%b op=%b", i, imm, flags, alu_op);
            end
        end
    endtask

    initial begin
        check(32'hFFF00093, 32'hFFFFFFFF, 8'b10000001, 0, 0, 4'b0000); // addi x1,x0,-1
        check(32'h002081B3, 32'h00000000, 8'b10000000, 0, 0, 4'b0000); // add x3,x1,x2
        check(32'h402081B3, 32'h00000000, 8'b10000000, 0, 0, 4'b1000); // sub x3,x1,x2
        check(32'h4040D093, 32'h00000404, 8'b10000001, 0, 0, 4'b1101); // srai x1,x1,4
        check(32'h0080A103, 32'h00000008, 8'b11000001, 0, 1, 4'b0000); // lw x2,8(x1)
        check(32'hFE20AE23, 32'hFFFFFFFC, 8'b00100001, 0, 0, 4'b0000); // sw x2,-4(x1)
        check(32'hFE208CE3, 32'hFFFFFFF8, 8'b00010000, 0, 0, 4'b0000); // beq x1,x2,-8
        check(32'h010000EF, 32'h00000010, 8'b10001000, 0, 2, 4'b0000); // jal x1,16
        check(32'h00008067, 32'h00000000, 8'b10000101, 0, 2, 4'b0000); // jalr x0,0(x1)
        check(32'h123452B7, 32'h12345000, 8'b10000001, 2, 0, 4'b0000); // lui x5,0x12345
        check(32'h12345297, 32'h12345000, 8'b10000001, 1, 0, 4'b0000); // auipc x5,0x12345
        check(32'h00000000, 32'h00000000, 8'b00000010, 0, 0, 4'b0000); // illegal
        if (errors == 0) $display("PASS: decoder");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
