`timescale 1ns/1ps

module instruction_memory_tb;

    reg [31:0] address;
    wire [31:0] instruction;

    integer pass_count;
    integer fail_count;

    // Design Under Test
    instruction_memory uut (
        .address(address),
        .instruction(instruction)
    );

    // Task to check instruction
    task check_instruction;
        input [31:0] test_address;
        input [31:0] expected_instruction;
        input [255:0] test_name;

        begin
            address = test_address;
            #1;

            if (instruction === expected_instruction) begin
                $display("PASS: %0s | Address = %h | Instruction = %h",
                         test_name, address, instruction);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Address = %h | Expected = %h | Got = %h",
                         test_name, address,
                         expected_instruction, instruction);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // Main test sequence
    initial begin

        $dumpfile("instruction_memory.vcd");
        $dumpvars(0, instruction_memory_tb);

        pass_count = 0;
        fail_count = 0;
        address = 32'b0;

        $display("------------------------------------------");
        $display(" INSTRUCTION MEMORY TESTBENCH");
        $display("------------------------------------------");

        // TEST 1: ADD
        check_instruction(
            32'h00000000,
            32'h002081B3,
            "Read ADD instruction"
        );

        // TEST 2: SUB
        check_instruction(
            32'h00000004,
            32'h40208233,
            "Read SUB instruction"
        );

        // TEST 3: AND
        check_instruction(
            32'h00000008,
            32'h0020F2B3,
            "Read AND instruction"
        );

        // TEST 4: OR
        check_instruction(
            32'h0000000C,
            32'h0020E333,
            "Read OR instruction"
        );

        // TEST 5: XOR
        check_instruction(
            32'h00000010,
            32'h0020C3B3,
            "Read XOR instruction"
        );

        // TEST 6: LW
        check_instruction(
            32'h00000014,
            32'h0040A403,
            "Read LW instruction"
        );

        // TEST 7: SW
        check_instruction(
            32'h00000018,
            32'h0080A423,
            "Read SW instruction"
        );

        // TEST 8: BEQ
        check_instruction(
            32'h0000001C,
            32'h00208463,
            "Read BEQ instruction"
        );

        // TEST 9: JAL
        check_instruction(
            32'h00000020,
            32'h008000EF,
            "Read JAL instruction"
        );

        // TEST 10: NOP at unused location
        check_instruction(
            32'h00000024,
            32'h00000013,
            "Read NOP instruction"
        );

        // TEST 11: Another unused location
        check_instruction(
            32'h00000040,
            32'h00000013,
            "Read NOP at unused address"
        );

        // TEST 12: Last valid word address
        check_instruction(
            32'h000003FC,
            32'h00000013,
            "Read last memory word"
        );

        // TEST 13: Unaligned address maps to same word
        check_instruction(
            32'h00000001,
            32'h002081B3,
            "Unaligned address mapping"
        );

        // TEST 14: Address with offset bits set
        check_instruction(
            32'h00000003,
            32'h002081B3,
            "Address offset mapping"
        );

        // TEST 15: Next word after first instruction
        check_instruction(
            32'h00000007,
            32'h40208233,
            "Second word offset mapping"
        );

        // Final report
        $display("------------------------------------------");
        $display(" TOTAL TESTS : %0d",
                 pass_count + fail_count);
        $display(" PASSED      : %0d", pass_count);
        $display(" FAILED      : %0d", fail_count);
        $display("------------------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule