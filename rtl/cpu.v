// Top level: core plus instruction and data memory
module cpu #(parameter IMEM_WORDS = 256, parameter PROGRAM = "sw/program.hex") (
    input         clk, rst,
    output        halted,
    output        illegal_instr,
    output [31:0] pc
);
    reg [31:0] imem [0:IMEM_WORDS-1];
    initial $readmemh(PROGRAM, imem);

    wire [31:0] instr = imem[pc[$clog2(IMEM_WORDS)+1:2]];
    wire        dmem_we;
    wire [2:0]  dmem_funct3;
    wire [31:0] dmem_addr, dmem_wdata, load_data;

    cpu_core u_core (.clk(clk), .rst(rst), .halted(halted),
        .illegal_instr(illegal_instr), .pc(pc), .instr(instr),
        .dmem_we(dmem_we), .dmem_funct3(dmem_funct3), .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata), .load_data(load_data));

    dmem u_dmem (.clk(clk), .we(dmem_we), .funct3(dmem_funct3),
                 .addr(dmem_addr), .wdata(dmem_wdata), .rdata(load_data));
endmodule
