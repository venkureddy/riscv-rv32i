`timescale 1ns/1ps
module tb_regfile;
    reg clk = 0, we = 0;
    reg  [4:0]  rs1 = 0, rs2 = 0, rd = 0;
    reg  [31:0] wd = 0;
    wire [31:0] rd1, rd2;
    integer i, errors = 0;

    regfile dut (.clk(clk), .we(we), .rs1(rs1), .rs2(rs2), .rd(rd),
                 .wd(wd), .rd1(rd1), .rd2(rd2));
    always #5 clk = ~clk;

    task write(input en, input [4:0] addr, input [31:0] data);
        begin
            @(negedge clk); we = en; rd = addr; wd = data;
            @(negedge clk); we = 0;
        end
    endtask

    task check(input [4:0] a, b, input [31:0] exp1, exp2);
        begin
            rs1 = a; rs2 = b; #1;
            if (rd1 !== exp1 || rd2 !== exp2) begin
                errors = errors + 1;
                $display("FAIL x%0d=%h x%0d=%h", a, rd1, b, rd2);
            end
        end
    endtask

    initial begin
        for (i = 0; i < 32; i = i + 1) write(1, i, 32'h1000 + i);
        check(0, 0, 0, 0);                               // x0 stays zero
        for (i = 1; i < 32; i = i + 1)
            check(i, 32 - i, 32'h1000 + i, 32'h1000 + 32 - i);
        write(0, 5, 32'hDEADBEEF);                       // write disabled
        check(5, 5, 32'h1005, 32'h1005);
        write(1, 5, 32'hCAFEF00D);                       // overwrite
        check(5, 6, 32'hCAFEF00D, 32'h1006);
        if (errors == 0) $display("PASS: register file");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
