`timescale 1ns/1ps

module immediate_generator_tb;

    reg  [31:0] instruction;
    reg  [2:0]  imm_select;

    wire [31:0] immediate;

    integer pass_count;
    integer fail_count;

    // Device Under Test
    immediate_generator uut (
        .instruction(instruction),
        .imm_select(imm_select),
        .immediate(immediate)
    );

    // Task to check output
    task check_immediate;

        input [31:0] expected;
        input [8*40:1] test_name;

        begin
            #10;

            if (immediate === expected) begin

                $display(
                    "PASS: %0s | Expected=%h | Actual=%h",
                    test_name, expected, immediate
                );

                pass_count = pass_count + 1;

            end
            else begin

                $display(
                    "FAIL: %0s | Expected=%h | Actual=%h",
                    test_name, expected, immediate
                );

                fail_count = fail_count + 1;

            end
        end

    endtask


    initial begin

        instruction = 32'b0;
        imm_select = 3'b000;

        pass_count = 0;
        fail_count = 0;

        $dumpfile("immediate_generator.vcd");
        $dumpvars(0, immediate_generator_tb);

        $display("====================================");
        $display("IMMEDIATE GENERATOR TEST STARTED");
        $display("====================================");


        // TEST 1: I-Type Positive
        imm_select = 3'b000;
        instruction = {12'h123, 20'b0};

        check_immediate(32'h00000123, "I-Type Positive");


        // TEST 2: I-Type Negative
        imm_select = 3'b000;
        instruction = {12'h800, 20'b0};

        check_immediate(32'hFFFFF800, "I-Type Negative");


        // TEST 3: I-Type Maximum Positive
        imm_select = 3'b000;
        instruction = {12'h7FF, 20'b0};

        check_immediate(32'h000007FF, "I-Type Max Positive");


        // TEST 4: S-Type Positive
        imm_select = 3'b001;
        instruction = {
            7'h09, 5'b0, 5'b0, 3'b0, 5'h03, 7'b0
        };

        check_immediate(32'h00000123, "S-Type Positive");


        // TEST 5: S-Type Negative
        imm_select = 3'b001;
        instruction = {
            7'h40, 5'b0, 5'b0, 3'b0, 5'h00, 7'b0
        };

        check_immediate(32'hFFFFF800, "S-Type Negative");


        // TEST 6: B-Type Positive
        imm_select = 3'b010;
        instruction = {
            1'b0, 6'b000000, 5'b0, 5'b0,
            3'b0, 4'b1010, 1'b0, 7'b0
        };

        check_immediate(32'h00000014, "B-Type Positive");


        // TEST 7: B-Type Negative
        imm_select = 3'b010;
        instruction = {
            1'b1, 6'b111111, 5'b0, 5'b0,
            3'b0, 4'b1000, 1'b1, 7'b0
        };

        check_immediate(32'hFFFFFFF0, "B-Type Negative");


        // TEST 8: B-Type Zero
        imm_select = 3'b010;
        instruction = 32'b0;

        check_immediate(32'h00000000, "B-Type Zero");


        // TEST 9: U-Type Positive
        imm_select = 3'b011;
        instruction = {20'hABCDE, 12'b0};

        check_immediate(32'hABCDE000, "U-Type Positive");


        // TEST 10: U-Type Sign Bit Set
        imm_select = 3'b011;
        instruction = {20'h80000, 12'b0};

        check_immediate(32'h80000000, "U-Type Sign Bit");


        // TEST 11: J-Type Positive
        imm_select = 3'b100;
        instruction = {
            1'b0, 10'b0000000000, 1'b0,
            8'h12, 5'b0, 7'b0
        };

        check_immediate(32'h00012000, "J-Type Positive");


        // TEST 12: J-Type Negative
        imm_select = 3'b100;
        instruction = {
            1'b1, 10'b0000000000, 1'b1,
            8'hFF, 5'b0, 7'b0
        };

        check_immediate(32'hFFFFF800, "J-Type Negative");


        // TEST 13: J-Type Zero
        imm_select = 3'b100;
        instruction = 32'b0;

        check_immediate(32'h00000000, "J-Type Zero");


        // TEST 14: Invalid Selection
        imm_select = 3'b101;
        instruction = 32'hFFFFFFFF;

        check_immediate(32'h00000000, "Invalid Selection");


        // TEST 15: I-Type Zero
        imm_select = 3'b000;
        instruction = 32'b0;

        check_immediate(32'h00000000, "I-Type Zero");


        // Final Result
        $display("====================================");
        $display("IMMEDIATE GENERATOR TEST COMPLETED");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("====================================");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;

    end

endmodule