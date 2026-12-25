`timescale 1ns/1ps

module single_cycle_cpu_invalid_verify_tb;

    reg clk = 0;
    reg reset = 1;

    wire [31:0] pc;
    wire [31:0] instruction;
    wire illegal_instr;

    integer pass_count = 0;
    integer fail_count = 0;

    single_cycle_cpu DUT (
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instruction(instruction),
        .illegal_instr(illegal_instr)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("day7_invalid_verify.vcd");
        $dumpvars(0, single_cycle_cpu_invalid_verify_tb);

        @(posedge clk);
        #1;

        // Initialize registers
        DUT.FRONTEND.RF.registers[1] = 32'd10;
        DUT.FRONTEND.RF.registers[2] = 32'd20;

        // Invalid opcode instruction
        DUT.FRONTEND.IMEM.memory[0] = 32'hFFFFFFFF;

        @(negedge clk);
        reset = 0;

        // Check illegal instruction before clock edge
        #1;

        if (illegal_instr === 1'b1) begin
            $display("PASS: Illegal instruction detected");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Illegal instruction not detected");
            fail_count = fail_count + 1;
        end

        // Execute invalid instruction
        @(posedge clk);
        #1;

        // Register x1 must remain unchanged
        if (DUT.FRONTEND.RF.registers[1] === 32'd10) begin
            $display("PASS: No unwanted register modification");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Register unexpectedly modified");
            fail_count = fail_count + 1;
        end

        // PC should advance normally
        if (pc === 32'd4) begin
            $display("PASS: PC advances to next instruction");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: PC value = %h", pc);
            fail_count = fail_count + 1;
        end

        $display("-----------------------------");
        $display("INVALID INSTRUCTION TEST");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("-----------------------------");

        $finish;

    end

endmodule
