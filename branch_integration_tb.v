`timescale 1ns/1ps

module branch_integration_tb;

    reg clk;
    reg reset;

    wire [31:0] current_pc;
    wire [31:0] writeback_data;
    wire [4:0] writeback_rd;
    wire writeback_enable;

    integer pass_count;
    integer fail_count;
    integer cycle_count;

    pipelined_cpu DUT (
        .clk(clk),
        .reset(reset),
        .current_pc(current_pc),
        .writeback_data(writeback_data),
        .writeback_rd(writeback_rd),
        .writeback_enable(writeback_enable)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("branch_integration_tb.vcd");
        $dumpvars(0, branch_integration_tb);

        clk = 0;
        reset = 1;

        pass_count = 0;
        fail_count = 0;
        cycle_count = 0;

        // Wait for instruction memory initialization
        #1;

        // =================================
        // PROGRAM
        // =================================

        // BEQ x1, x2, +8
        DUT.FETCH.IMEM.memory[0] = 32'h00208463;

        // WRONG PATH: ADDI x3, x0, 99
        DUT.FETCH.IMEM.memory[1] = 32'h06300193;

        // BRANCH TARGET: ADDI x4, x0, 7
        DUT.FETCH.IMEM.memory[2] = 32'h00700213;

        // Remaining instructions = NOP
        DUT.FETCH.IMEM.memory[3] = 32'h00000013;
        DUT.FETCH.IMEM.memory[4] = 32'h00000013;
        DUT.FETCH.IMEM.memory[5] = 32'h00000013;
        DUT.FETCH.IMEM.memory[6] = 32'h00000013;
        DUT.FETCH.IMEM.memory[7] = 32'h00000013;

        // =================================
        // RESET
        // =================================

        #20;
        reset = 0;

        // Initialize source registers
        // Both values are equal, so BEQ is taken.

        DUT.DECODE.RF.registers[1] = 32'd5;
        DUT.DECODE.RF.registers[2] = 32'd5;

        $display("--------------------------------");
        $display("BEQ TAKEN INTEGRATION TEST");
        $display("--------------------------------");

        // Run the processor
        repeat (12) begin
            @(posedge clk);
            #1;

            cycle_count = cycle_count + 1;

            $display(
                "Cycle=%0d | PC=%h | x3=%0d | x4=%0d",
                cycle_count,
                current_pc,
                DUT.DECODE.RF.registers[3],
                DUT.DECODE.RF.registers[4]
            );
        end

        // =================================
        // CHECK 1: WRONG PATH FLUSH
        // =================================

        if (DUT.DECODE.RF.registers[3] == 32'd0) begin
            $display("PASS: Wrong-path instruction flushed");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: Wrong-path instruction executed");
            fail_count = fail_count + 1;
        end

        // =================================
        // CHECK 2: BRANCH TARGET EXECUTION
        // =================================

        if (DUT.DECODE.RF.registers[4] == 32'd7) begin
            $display("PASS: Branch target instruction executed");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: Branch target instruction not executed");
            fail_count = fail_count + 1;
        end

        // =================================
        // FINAL SUMMARY
        // =================================

        $display("--------------------------------");
        $display("BEQ TEST SUMMARY");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("--------------------------------");

        if (pass_count == 2 && fail_count == 0)
            $display("BEQ TAKEN TEST PASSED");
        else
            $display("BEQ TAKEN TEST FAILED");

        $finish;

    end

endmodule