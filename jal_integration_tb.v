`timescale 1ns/1ps

module jal_integration_tb;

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

        $dumpfile("jal_integration_tb.vcd");
        $dumpvars(0, jal_integration_tb);

        clk = 0;
        reset = 1;

        pass_count = 0;
        fail_count = 0;
        cycle_count = 0;

        #1;

        // =================================
        // PROGRAM
        // =================================

        // Address 0:
        // JAL x1, +8
        // x1 = PC + 4
        // Jump to address 8

        DUT.FETCH.IMEM.memory[0] = 32'h008000EF;

        // Address 4:
        // WRONG PATH
        // ADDI x3, x0, 99

        DUT.FETCH.IMEM.memory[1] = 32'h06300193;

        // Address 8:
        // JAL TARGET
        // ADDI x2, x0, 7

        DUT.FETCH.IMEM.memory[2] = 32'h00700113;

        // NOP instructions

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

        $display("--------------------------------");
        $display("JAL INTEGRATION TEST");
        $display("--------------------------------");

        // =================================
        // RUN CPU
        // =================================

        repeat (12) begin

            @(posedge clk);
            #1;

            cycle_count = cycle_count + 1;

            $display(
                "Cycle=%0d | PC=%h | x1=%0d | x2=%0d | x3=%0d",
                cycle_count,
                current_pc,
                DUT.DECODE.RF.registers[1],
                DUT.DECODE.RF.registers[2],
                DUT.DECODE.RF.registers[3]
            );

        end

        // =================================
        // CHECK 1: JAL LINK ADDRESS
        // =================================

        if (DUT.DECODE.RF.registers[1] == 32'd4) begin
            $display("PASS: JAL PC+4 link address");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: JAL PC+4 link address");
            fail_count = fail_count + 1;
        end

        // =================================
        // CHECK 2: JAL TARGET
        // =================================

        if (DUT.DECODE.RF.registers[2] == 32'd7) begin
            $display("PASS: JAL target executed");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: JAL target execution");
            fail_count = fail_count + 1;
        end

        // =================================
        // CHECK 3: WRONG PATH FLUSH
        // =================================

        if (DUT.DECODE.RF.registers[3] == 32'd0) begin
            $display("PASS: JAL wrong path flushed");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: JAL wrong path executed");
            fail_count = fail_count + 1;
        end

        // =================================
        // SUMMARY
        // =================================

        $display("--------------------------------");
        $display("JAL TEST SUMMARY");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("--------------------------------");

        if (pass_count == 3 && fail_count == 0)
            $display("JAL INTEGRATION TEST PASSED");
        else
            $display("JAL INTEGRATION TEST FAILED");

        $finish;

    end

endmodule