`timescale 1ns/1ps

module branch_target_generator_tb;

    reg [31:0] pc;
    reg [31:0] immediate;

    wire [31:0] branch_target;

    integer pass_count;
    integer fail_count;

    branch_target_generator uut (
        .pc(pc),
        .immediate(immediate),
        .branch_target(branch_target)
    );

    task check_target;
        input [31:0] expected;
        input [255:0] test_name;

        begin
            #1;

            if (branch_target === expected) begin
                $display("PASS: %0s | Target = %h",
                         test_name, branch_target);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected = %h | Got = %h",
                         test_name, expected, branch_target);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("branch_target_generator.vcd");
        $dumpvars(0, branch_target_generator_tb);

        pass_count = 0;
        fail_count = 0;

        $display("----------------------------------");
        $display(" BRANCH TARGET GENERATOR TEST");
        $display("----------------------------------");

        // TEST 1
        pc = 32'h00000010;
        immediate = 32'h00000008;
        check_target(32'h00000018, "Positive offset");

        // TEST 2
        pc = 32'h00000020;
        immediate = 32'hFFFFFFF8;
        check_target(32'h00000018, "Negative offset");

        // TEST 3
        pc = 32'h00000100;
        immediate = 32'h00000020;
        check_target(32'h00000120, "Large positive offset");

        // TEST 4
        pc = 32'h00000100;
        immediate = 32'hFFFFFFE0;
        check_target(32'h000000E0, "Large negative offset");

        // TEST 5
        pc = 32'h00000000;
        immediate = 32'h00000000;
        check_target(32'h00000000, "Zero address");

        // TEST 6
        pc = 32'hFFFFFFFC;
        immediate = 32'h00000004;
        check_target(32'h00000000, "32-bit address overflow");

        // TEST 7
        pc = 32'h80000000;
        immediate = 32'h00000010;
        check_target(32'h80000010, "High address");

        // Final report
        $display("----------------------------------");
        $display("TOTAL TESTS : %0d",
                 pass_count + fail_count);
        $display("PASSED      : %0d", pass_count);
        $display("FAILED      : %0d", fail_count);
        $display("----------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule