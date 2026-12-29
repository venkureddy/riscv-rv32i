// Data memory (little-endian) with byte, halfword and word access.
// Accesses are assumed to be naturally aligned.
module dmem #(parameter WORDS = 256) (
    input             clk, we,
    input      [2:0]  funct3,
    input      [31:0] addr, wdata,
    output reg [31:0] rdata
);
    reg [31:0] mem [0:WORDS-1];
    wire [$clog2(WORDS)-1:0] idx = addr[$clog2(WORDS)+1:2];
    wire [31:0] shifted = mem[idx] >> {addr[1:0], 3'b000};
    reg  [3:0]  strb;
    wire [31:0] wshift = wdata << {addr[1:0], 3'b000};

    always @(*) begin
        case (funct3)
            3'b000:  rdata = {{24{shifted[7]}},  shifted[7:0]};   // LB
            3'b001:  rdata = {{16{shifted[15]}}, shifted[15:0]};  // LH
            3'b100:  rdata = {24'b0, shifted[7:0]};               // LBU
            3'b101:  rdata = {16'b0, shifted[15:0]};              // LHU
            default: rdata = shifted;                             // LW
        endcase
        case (funct3)
            3'b000:  strb = 4'b0001 << addr[1:0];                 // SB
            3'b001:  strb = 4'b0011 << addr[1:0];                 // SH
            default: strb = 4'b1111;                              // SW
        endcase
    end

    always @(posedge clk)
        if (we) begin
            if (strb[0]) mem[idx][7:0]   <= wshift[7:0];
            if (strb[1]) mem[idx][15:8]  <= wshift[15:8];
            if (strb[2]) mem[idx][23:16] <= wshift[23:16];
            if (strb[3]) mem[idx][31:24] <= wshift[31:24];
        end
endmodule
