`timescale 1ns/1ps
// Self-checking testbench with hand-calculated expected values
module tb_alu;
    reg  [31:0] a, b;
    reg  [3:0]  op;
    wire [31:0] y;
    wire        zero;
    integer tests = 0, errors = 0;

    alu dut (.a(a), .b(b), .op(op), .y(y), .zero(zero));

    task check(input [3:0] t_op, input [31:0] t_a, t_b, expected);
        begin
            op = t_op; a = t_a; b = t_b; #10;
            tests = tests + 1;
            if (y !== expected || zero !== (expected == 0)) begin
                errors = errors + 1;
                $display("FAIL op=%b a=%h b=%h got=%h expected=%h",
                         op, a, b, y, expected);
            end
        end
    endtask

    initial begin
        $dumpfile("alu.vcd"); $dumpvars(0, tb_alu);
        check(4'b0000, 32'd5,         32'd7,  32'd12);          // ADD
        check(4'b0000, 32'hFFFFFFFF,  32'd1,  32'd0);           // overflow wraps
        check(4'b1000, 32'd5,         32'd7,  32'hFFFFFFFE);    // SUB
        check(4'b0001, 32'd1,         32'd31, 32'h80000000);    // SLL
        check(4'b0001, 32'd1,         32'd32, 32'd1);           // only b[4:0]
        check(4'b0010, 32'hFFFFFFFF,  32'd1,  32'd1);           // SLT: -1 < 1
        check(4'b0011, 32'hFFFFFFFF,  32'd1,  32'd0);           // SLTU
        check(4'b0100, 32'hF0F0F0F0,  32'hFFFF0000, 32'h0F0FF0F0); // XOR
        check(4'b0101, 32'h80000000,  32'd4,  32'h08000000);    // SRL
        check(4'b1101, 32'h80000000,  32'd4,  32'hF8000000);    // SRA
        check(4'b0110, 32'h0000FF00,  32'h000000FF, 32'h0000FFFF); // OR
        check(4'b0111, 32'h0000FF00,  32'h00000FF0, 32'h00000F00); // AND
        if (errors == 0) $display("PASS: %0d tests", tests);
        else             $display("FAIL: %0d of %0d tests", errors, tests);
        $finish;
    end
endmodule
