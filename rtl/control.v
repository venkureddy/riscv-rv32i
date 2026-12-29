// Main decoder. Note: flags unknown opcodes only, not bad funct fields.
module control (
    input      [31:0] instr,
    output reg        reg_write, mem_read, mem_write,
    output reg        branch, jal, jalr, illegal,
    output reg        alu_b_imm,        // 0: rs2, 1: immediate
    output reg [1:0]  alu_a_sel,        // 0: rs1, 1: PC, 2: zero
    output reg [1:0]  wb_sel,           // 0: ALU, 1: memory, 2: PC+4
    output reg [3:0]  alu_op
);
    wire [2:0] funct3 = instr[14:12];
    wire       bit30  = instr[30];

    always @(*) begin
        // safe defaults prevent latches
        reg_write = 0; mem_read = 0; mem_write = 0;
        branch = 0; jal = 0; jalr = 0; illegal = 0;
        alu_b_imm = 0; alu_a_sel = 2'd0; wb_sel = 2'd0; alu_op = 4'b0000;
        case (instr[6:0])
            7'b0110011: begin                            // R-type
                reg_write = 1; alu_op = {bit30, funct3};
            end
            7'b0010011: begin                            // I-type ALU
                reg_write = 1; alu_b_imm = 1;
                // bit 30 matters only for shifts right (SRAI)
                alu_op = {bit30 & (funct3 == 3'b101), funct3};
            end
            7'b0000011: begin                            // loads
                reg_write = 1; mem_read = 1; alu_b_imm = 1; wb_sel = 2'd1;
            end
            7'b0100011: begin mem_write = 1; alu_b_imm = 1; end   // stores
            7'b1100011: branch = 1;                      // branches
            7'b1101111: begin reg_write = 1; jal = 1; wb_sel = 2'd2; end
            7'b1100111: begin                            // JALR
                reg_write = 1; jalr = 1; alu_b_imm = 1; wb_sel = 2'd2;
            end
            7'b0110111: begin                            // LUI
                reg_write = 1; alu_a_sel = 2'd2; alu_b_imm = 1;
            end
            7'b0010111: begin                            // AUIPC
                reg_write = 1; alu_a_sel = 2'd1; alu_b_imm = 1;
            end
            default: illegal = 1;
        endcase
    end
endmodule
