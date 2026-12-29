// RV32I ALU (purely combinational)
module alu (
    input      [31:0] a,
    input      [31:0] b,
    input      [3:0]  op,      // {funct7[5], funct3}
    output reg [31:0] y,
    output            zero
);
    always @(*) begin
        case (op)
            4'b0000: y = a + b;                                  // ADD
            4'b1000: y = a - b;                                  // SUB
            4'b0001: y = a << b[4:0];                            // SLL
            4'b0010: y = {31'b0, $signed(a) < $signed(b)};       // SLT
            4'b0011: y = {31'b0, a < b};                         // SLTU
            4'b0100: y = a ^ b;                                  // XOR
            4'b0101: y = a >> b[4:0];                            // SRL
            4'b1101: y = $signed(a) >>> b[4:0];                  // SRA
            4'b0110: y = a | b;                                  // OR
            4'b0111: y = a & b;                                  // AND
            default: y = 32'b0;
        endcase
    end
    assign zero = (y == 32'b0);
endmodule
