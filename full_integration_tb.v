`timescale 1ns/1ps

module full_integration_tb;

    reg clk;
    reg reset;

    wire [31:0] current_pc;
    wire [31:0] writeback_data;
    wire [4:0] writeback_rd;
    wire writeback_enable;

    integer i;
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

    // =====================================
    // REGISTER CHECK TASK
    // =====================================

    task check_register;
        input integer reg_num;
        input [31:0] expected;

        begin
            if (DUT.DECODE.RF.registers[reg_num] === expected) begin
                $display("PASS: x%0d = %h",
                    reg_num,
                    DUT.DECODE.RF.registers[reg_num]);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: x%0d Expected=%h Actual=%h",
                    reg_num,
                    expected,
                    DUT.DECODE.RF.registers[reg_num]);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // =====================================
    // MEMORY CHECK TASK
    // =====================================

    task check_memory;
        input integer mem_index;
        input [31:0] expected;

        begin
            if (DUT.MEMORY.MEM.DMEM.memory[mem_index] === expected) begin
                $display("PASS: Memory[%0d] = %h",
                    mem_index,
                    DUT.MEMORY.MEM.DMEM.memory[mem_index]);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: Memory[%0d] Expected=%h Actual=%h",
                    mem_index,
                    expected,
                    DUT.MEMORY.MEM.DMEM.memory[mem_index]);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // =====================================
    // MAIN TEST
    // =====================================

    initial begin

        $dumpfile("final_integration.vcd");

        $dumpfile("final_integration.vcd");
$dumpvars(0, full_integration_tb);
        
        

        clk = 0;
        reset = 1;

        pass_count = 0;
        fail_count = 0;

        // Initialize instruction memory
        for (i = 0; i < 256; i = i + 1)
            DUT.FETCH.IMEM.memory[i] = 32'h00000013;

        // ADDI x1, x0, 4
        DUT.FETCH.IMEM.memory[0]  = 32'h00400093;

        // ADDI x2, x0, 85
        DUT.FETCH.IMEM.memory[1]  = 32'h05500113;

        // SW x2, 0(x1)
        DUT.FETCH.IMEM.memory[2]  = 32'h0020A023;

        // LW x3, 0(x1)
        DUT.FETCH.IMEM.memory[3]  = 32'h0000A183;

        // ADD x4, x3, x2
        DUT.FETCH.IMEM.memory[4]  = 32'h00218233;

        // ADDI x6, x0, 170
        DUT.FETCH.IMEM.memory[5]  = 32'h0AA00313;

        // BEQ x4, x6, +8
        DUT.FETCH.IMEM.memory[6]  = 32'h00620463;

        // Wrong path
        DUT.FETCH.IMEM.memory[7]  = 32'h06300393;

        // ADDI x8, x0, 7
        DUT.FETCH.IMEM.memory[8]  = 32'h00700413;

        // JAL x9, +8
        DUT.FETCH.IMEM.memory[9]  = 32'h008004EF;

        // Wrong path
        DUT.FETCH.IMEM.memory[10] = 32'h06300513;

        // ADDI x11, x0, 11
        DUT.FETCH.IMEM.memory[11] = 32'h00B00593;

        // ADDI x12, x0, 60
        DUT.FETCH.IMEM.memory[12] = 32'h03C00613;

        // JALR x13, 0(x12)
        DUT.FETCH.IMEM.memory[13] = 32'h000606E7;

        // Wrong path
        DUT.FETCH.IMEM.memory[14] = 32'h06300713;

        // ADDI x15, x0, 15
        DUT.FETCH.IMEM.memory[15] = 32'h00F00793;

        // Release reset
        #20;
        reset = 0;

        // Run CPU
        repeat (35) @(posedge clk);
        #2;

        // =====================================
        // AUTOMATED VERIFICATION
        // =====================================

        $display("\n==================================");
        $display(" FINAL AUTOMATED VERIFICATION");
        $display("==================================");

        check_register(0,  32'd0);
        check_register(1,  32'd4);
        check_register(2,  32'd85);
        check_register(3,  32'd85);
        check_register(4,  32'd170);
        check_register(5,  32'd0);
        check_register(6,  32'd170);
        check_register(7,  32'd0);
        check_register(8,  32'd7);
        check_register(9,  32'd40);
        check_register(10, 32'd0);
        check_register(11, 32'd11);
        check_register(12, 32'd60);
        check_register(13, 32'd56);
        check_register(14, 32'd0);
        check_register(15, 32'd15);

        check_memory(1, 32'd85);

        // =====================================
        // SUMMARY
        // =====================================

        $display("\n==================================");
        $display("       VERIFICATION SUMMARY");
        $display("==================================");

        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);

        if (fail_count == 0)
            $display("FINAL RESULT: ALL TESTS PASSED");
        else
            $display("FINAL RESULT: TESTS FAILED");

        $display("==================================");

        $finish;

    end

endmodule