`timescale 1ns/1ps

module single_cycle_cpu_lw_sw_tb;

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

        $dumpfile("day7_lw_sw.vcd");
        $dumpvars(0, single_cycle_cpu_lw_sw_tb);

        // Reset CPU
        @(posedge clk);
        #1;

        // Prepare source registers
        DUT.FRONTEND.RF.registers[1] = 32'h00000100;
        DUT.FRONTEND.RF.registers[2] = 32'h12345678;

        // SW x2, 0(x1)
        DUT.FRONTEND.IMEM.memory[0] = 32'h0020A023;

        // LW x3, 0(x1)
        DUT.FRONTEND.IMEM.memory[1] = 32'h0000A183;

        // Release reset
        @(negedge clk);
        reset = 0;

        // Execute SW
        @(posedge clk);
        #1;

        if (DUT.DATA_MEMORY_STAGE.DMEM.memory[64]
                                      === 32'h12345678) begin
            $display("PASS: SW stores data in memory");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: SW memory write");
            $display("Expected = 12345678");
            $display("Actual = %h",
                DUT.DATA_MEMORY_STAGE.DMEM.memory[64]);
            fail_count = fail_count + 1;
        end

        // Execute LW
        @(posedge clk);
        #1;

        if (DUT.FRONTEND.RF.registers[3]
                                      === 32'h12345678) begin
            $display("PASS: LW loads data into x3");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: LW register write");
            $display("Expected = 12345678");
            $display("Actual = %h",
                DUT.FRONTEND.RF.registers[3]);
            fail_count = fail_count + 1;
        end

        $display("-----------------------------");
        $display("LW/SW VERIFICATION");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("-----------------------------");

        $finish;

    end

endmodule