`timescale 1ns/1ps

module program_counter_tb;

    reg clk;
    reg reset;
    reg pc_write;
    reg [31:0] next_pc;

    wire [31:0] pc;

    integer pass_count;
    integer fail_count;

    // DUT: Design Under Test
    program_counter uut (
        .clk(clk),
        .reset(reset),
        .pc_write(pc_write),
        .next_pc(next_pc),
        .pc(pc)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Task to check PC value
    task check_pc;
        input [31:0] expected_pc;
        input [255:0] test_name;

        begin
            #1;

            if (pc === expected_pc) begin
                $display("PASS: %0s | PC = %h",
                         test_name, pc);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected = %h, Got = %h",
                         test_name, expected_pc, pc);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // Main test sequence
    initial begin

        $dumpfile("program_counter.vcd");
        $dumpvars(0, program_counter_tb);

        pass_count = 0;
        fail_count = 0;

        reset = 0;
        pc_write = 0;
        next_pc = 32'b0;

        $display("--------------------------------");
        $display(" PROGRAM COUNTER TESTBENCH");
        $display("--------------------------------");

        // TEST 1: Reset PC
        #2;
        reset = 1;
        #2;
        check_pc(32'h00000000, "Reset PC to zero");

        // TEST 2: Release reset
        @(negedge clk);
        reset = 0;
        pc_write = 1;
        next_pc = 32'h00000004;

        // TEST 3: First PC update
        @(posedge clk);
        check_pc(32'h00000004, "PC update to 0x04");

        // TEST 4: Second PC update
        @(negedge clk);
        next_pc = 32'h00000008;

        @(posedge clk);
        check_pc(32'h00000008, "PC update to 0x08");

        // TEST 5: Third PC update
        @(negedge clk);
        next_pc = 32'h0000000C;

        @(posedge clk);
        check_pc(32'h0000000C, "PC update to 0x0C");

        // TEST 6: PC hold when pc_write = 0
        @(negedge clk);
        pc_write = 0;
        next_pc = 32'h00000020;

        @(posedge clk);
        check_pc(32'h0000000C, "PC hold condition");

        // TEST 7: Update after hold
        @(negedge clk);
        pc_write = 1;
        next_pc = 32'h00000010;

        @(posedge clk);
        check_pc(32'h00000010, "PC update after hold");

        // TEST 8: Branch target address
        @(negedge clk);
        next_pc = 32'h00000100;

        @(posedge clk);
        check_pc(32'h00000100, "Branch target address");

        // TEST 9: Jump target address
        @(negedge clk);
        next_pc = 32'h00001000;

        @(posedge clk);
        check_pc(32'h00001000, "Jump target address");

        // TEST 10: Large address update
        @(negedge clk);
        next_pc = 32'h80000000;

        @(posedge clk);
        check_pc(32'h80000000, "Large address update");

        // TEST 11: Reset while PC contains data
        @(negedge clk);
        reset = 1;

        #1;
        check_pc(32'h00000000, "Asynchronous reset");

        // TEST 12: Update after reset
        @(negedge clk);
        reset = 0;
        pc_write = 1;
        next_pc = 32'h00000004;

        @(posedge clk);
        check_pc(32'h00000004, "Update after reset");

        // Final result
        #2;

        $display("--------------------------------");
        $display(" TOTAL TESTS : %0d",
                 pass_count + fail_count);
        $display(" PASSED      : %0d", pass_count);
        $display(" FAILED      : %0d", fail_count);
        $display("--------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule