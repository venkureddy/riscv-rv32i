`timescale 1ns/1ps
// Runs sw/program.hex and checks final register and memory values
module tb_cpu;
    reg clk = 0, rst = 1;
    wire halted, illegal_instr;
    wire [31:0] pc;
    integer errors = 0, checks = 0, cycles = 0;

    cpu dut (.clk(clk), .rst(rst), .halted(halted),
             .illegal_instr(illegal_instr), .pc(pc));
    always #5 clk = ~clk;
    always @(posedge clk) if (!rst && !halted) cycles = cycles + 1;

    task check(input [4:0] r, input [31:0] expected);
        reg [31:0] got;
        begin
            checks = checks + 1;
            got = dut.u_core.u_rf.regs[r];
            if (got !== expected) begin
                errors = errors + 1;
                $display("FAIL x%0d = %h, expected %h", r, got, expected);
            end
        end
    endtask

    initial begin #100000; $display("FAIL: timeout"); $finish; end

    initial begin
        $dumpfile("cpu.vcd"); $dumpvars(0, tb_cpu);
        repeat (2) @(negedge clk); rst = 0;
        wait (halted === 1'b1); @(negedge clk);
        checks = checks + 1;
        if (illegal_instr !== 1'b0) begin errors = errors + 1; $display("FAIL: illegal"); end
        check(1, 55);            check(4, 55);
        check(6, 32'hFFFFFF80);  check(7, 32'h80);
        check(9, 32'hFFFF8001);  check(10, 32'h8001);
        check(11, 32'hFFFFFFE0); check(12, 32'hF);
        check(13, 220);          check(14, 44);
        check(15, 1);            check(16, 0);
        check(18, 99);           check(20, 0);
        check(22, 60);           check(23, 3);       check(24, 63);      check(25, 0);
        check(2, 7);                 check(19, 32'h737);
        check(26, 32'h1B800);        check(27, 32'h001FFFFF);
        check(28, 32'hFFFFFFFF);     check(29, 1);
        check(30, 1);                check(31, 32'hC8);
        check(17, 32'h98);           // JAL link address
        check(21, 32'hD8);           // AUIPC result
        checks = checks + 1;
        if (dut.u_dmem.mem[0] !== 55) begin errors = errors + 1; $display("FAIL: mem[0]"); end
        $display("Checks passed: %0d, failed: %0d, cycles: %0d",
                 checks - errors, errors, cycles);
        if (errors == 0) $display("PASS: CPU test program");
        else             $display("FAIL");
        $finish;
    end
endmodule
