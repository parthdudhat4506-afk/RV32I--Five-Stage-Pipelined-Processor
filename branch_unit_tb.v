`timescale 1ns/1ps

module branch_unit_tb;

    reg [31:0] data_a;
    reg [31:0] data_b;
    reg [2:0] funct3;
    reg branch;

    wire branch_taken;

    integer pass_count;
    integer fail_count;

    // DUT
    branch_unit uut (
        .data_a(data_a),
        .data_b(data_b),
        .funct3(funct3),
        .branch(branch),
        .branch_taken(branch_taken)
    );

    // Check task
    task check_branch;
        input expected;
        input [255:0] test_name;

        begin
            #1;

            if (branch_taken === expected) begin
                $display("PASS: %0s | Branch Taken = %b",
                         test_name, branch_taken);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected = %b | Got = %b",
                         test_name, expected, branch_taken);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("branch_unit.vcd");
        $dumpvars(0, branch_unit_tb);

        pass_count = 0;
        fail_count = 0;

        data_a = 0;
        data_b = 0;
        funct3 = 0;
        branch = 0;

        $display("----------------------------------");
        $display(" BRANCH UNIT TESTBENCH");
        $display("----------------------------------");

        // TEST 1: BEQ - Equal
        data_a = 32'd10;
        data_b = 32'd10;
        funct3 = 3'b000;
        branch = 1;
        check_branch(1'b1, "BEQ equal");

        // TEST 2: BEQ - Not equal
        data_a = 32'd10;
        data_b = 32'd20;
        check_branch(1'b0, "BEQ not equal");

        // TEST 3: BNE - Not equal
        funct3 = 3'b001;
        check_branch(1'b1, "BNE not equal");

        // TEST 4: BNE - Equal
        data_a = 32'd10;
        data_b = 32'd10;
        check_branch(1'b0, "BNE equal");

        // TEST 5: BLT - Signed less than
        data_a = 32'hFFFFFFFF; // -1
        data_b = 32'd1;
        funct3 = 3'b100;
        check_branch(1'b1, "BLT signed less than");

        // TEST 6: BLT - Not less than
        data_a = 32'd5;
        data_b = 32'd2;
        check_branch(1'b0, "BLT not less than");

        // TEST 7: BGE - Signed greater or equal
        data_a = 32'd5;
        data_b = 32'd5;
        funct3 = 3'b101;
        check_branch(1'b1, "BGE equal");

        // TEST 8: BGE - Negative comparison
        data_a = 32'hFFFFFFFF; // -1
        data_b = 32'd1;
        check_branch(1'b0, "BGE signed comparison");

        // TEST 9: BLTU - Unsigned less than
        data_a = 32'd5;
        data_b = 32'd10;
        funct3 = 3'b110;
        check_branch(1'b1, "BLTU less than");

        // TEST 10: BLTU - Unsigned not less than
        data_a = 32'hFFFFFFFF;
        data_b = 32'd1;
        check_branch(1'b0, "BLTU unsigned comparison");

        // TEST 11: BGEU - Unsigned greater or equal
        data_a = 32'hFFFFFFFF;
        data_b = 32'd1;
        funct3 = 3'b111;
        check_branch(1'b1, "BGEU greater");

        // TEST 12: BGEU - Unsigned less
        data_a = 32'd1;
        data_b = 32'd10;
        check_branch(1'b0, "BGEU less");

        // TEST 13: Branch disabled
        branch = 0;
        check_branch(1'b0, "Branch disabled");

        // TEST 14: Invalid funct3
        branch = 1;
        funct3 = 3'b010;
        check_branch(1'b0, "Invalid branch funct3");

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