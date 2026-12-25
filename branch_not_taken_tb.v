`timescale 1ns/1ps

module branch_not_taken_tb;

    reg clk;
    reg reset;

    wire [31:0] current_pc;
    wire [31:0] writeback_data;
    wire [4:0] writeback_rd;
    wire writeback_enable;

    integer pass_count;
    integer fail_count;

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

        $dumpfile("branch_not_taken_tb.vcd");
        $dumpvars(0, branch_not_taken_tb);

        clk = 0;
        reset = 1;
        pass_count = 0;
        fail_count = 0;

        #1;

        // =================================
        // PROGRAM
        // =================================

        // BEQ x1, x2, +8
        DUT.FETCH.IMEM.memory[0] = 32'h00208463;

        // ADDI x3, x0, 10
        // Must execute because BEQ is not taken.
        DUT.FETCH.IMEM.memory[1] = 32'h00A00193;

        // BNE x1, x2, +8
        DUT.FETCH.IMEM.memory[2] = 32'h00209463;

        // WRONG PATH: ADDI x5, x0, 99
        DUT.FETCH.IMEM.memory[3] = 32'h06300293;

        // BNE target: ADDI x4, x0, 20
        DUT.FETCH.IMEM.memory[4] = 32'h01400213;

        DUT.FETCH.IMEM.memory[5] = 32'h00000013;
        DUT.FETCH.IMEM.memory[6] = 32'h00000013;
        DUT.FETCH.IMEM.memory[7] = 32'h00000013;

        // =================================
        // RESET
        // =================================

        #20;
        reset = 0;

        DUT.DECODE.RF.registers[1] = 32'd5;
        DUT.DECODE.RF.registers[2] = 32'd8;

        $display("--------------------------------");
        $display("BEQ NOT TAKEN + BNE TEST");
        $display("--------------------------------");

        repeat (18) begin
            @(posedge clk);
            #1;

            $display(
                "PC=%h | x3=%0d | x4=%0d | x5=%0d",
                current_pc,
                DUT.DECODE.RF.registers[3],
                DUT.DECODE.RF.registers[4],
                DUT.DECODE.RF.registers[5]
            );
        end

        // =================================
        // CHECK 1: BEQ NOT TAKEN
        // =================================

        if (DUT.DECODE.RF.registers[3] == 32'd10) begin
            $display("PASS: BEQ not taken");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: BEQ not taken");
            fail_count = fail_count + 1;
        end

        // =================================
        // CHECK 2: BNE TARGET
        // =================================

        if (DUT.DECODE.RF.registers[4] == 32'd20) begin
            $display("PASS: BNE target executed");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: BNE target");
            fail_count = fail_count + 1;
        end

        // =================================
        // CHECK 3: WRONG PATH
        // =================================

        if (DUT.DECODE.RF.registers[5] == 32'd0) begin
            $display("PASS: BNE wrong path flushed");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: BNE wrong path executed");
            fail_count = fail_count + 1;
        end

        $display("--------------------------------");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule