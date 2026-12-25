`timescale 1ns/1ps

module single_cycle_cpu_utype_verify_tb;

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

        $dumpfile("day7_utype_verify.vcd");
        $dumpvars(0, single_cycle_cpu_utype_verify_tb);

        @(posedge clk);
        #1;

        // LUI x5, 0x12345
        DUT.FRONTEND.IMEM.memory[0] = 32'h123452B7;

        @(negedge clk);
        reset = 0;

        @(posedge clk);
        #1;

        if (DUT.FRONTEND.RF.registers[5] === 32'h12345000) begin
            $display("PASS: LUI");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: LUI Actual=%h",
                DUT.FRONTEND.RF.registers[5]);
            fail_count = fail_count + 1;
        end

        // Reset for AUIPC
        reset = 1;
        @(posedge clk);
        #1;

        // AUIPC x6, 0x00001
        // PC = 0, expected result = 0x00001000
        DUT.FRONTEND.IMEM.memory[0] = 32'h00001317;

        @(negedge clk);
        reset = 0;

        @(posedge clk);
        #1;

        if (DUT.FRONTEND.RF.registers[6] === 32'h00001000) begin
            $display("PASS: AUIPC");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: AUIPC Actual=%h",
                DUT.FRONTEND.RF.registers[6]);
            fail_count = fail_count + 1;
        end

        $display("-----------------------------");
        $display("DAY 7 U-TYPE VERIFICATION");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("-----------------------------");

        $finish;
    end

endmodule