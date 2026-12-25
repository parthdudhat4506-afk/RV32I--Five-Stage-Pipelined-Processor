`timescale 1ns/1ps

module cpu_control_decode_tb;

    reg [31:0] instruction;

    wire [6:0] opcode;
    wire [2:0] funct3;
    wire [6:0] funct7;

    wire reg_write;
    wire mem_read;
    wire mem_write;
    wire alu_src;
    wire [4:0] alu_control;
    wire [2:0] imm_select;
    wire branch;
    wire jump;
    wire branch_ne;
    wire [1:0] result_src;
    wire illegal_instr;
    wire [31:0] immediate;

    integer pass_count;
    integer fail_count;

    // Extract instruction fields
    assign opcode = instruction[6:0];
    assign funct3 = instruction[14:12];
    assign funct7 = instruction[31:25];

    // DUT
    cpu_control_decode uut (
        .instruction(instruction),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),

        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .alu_control(alu_control),
        .imm_select(imm_select),
        .branch(branch),
        .jump(jump),
        .branch_ne(branch_ne),
        .result_src(result_src),
        .illegal_instr(illegal_instr),

        .immediate(immediate)
    );

    // Combine all control outputs for comparison
    wire [17:0] actual_control;

    assign actual_control = {
        reg_write,
        mem_read,
        mem_write,
        alu_src,
        alu_control,
        imm_select,
        branch,
        jump,
        branch_ne,
        result_src,
        illegal_instr
    };

    // Test task
    task check_case;
        input [31:0] test_instruction;
        input [17:0] expected_control;
        input [31:0] expected_immediate;
        input [255:0] test_name;

        begin
            instruction = test_instruction;
            #2;

            if ((actual_control === expected_control) &&
                (immediate === expected_immediate)) begin

                $display("PASS: %0s | Immediate = %h",
                         test_name, immediate);

                pass_count = pass_count + 1;
            end
            else begin

                $display("FAIL: %0s", test_name);

                $display("Expected Control = %b",
                         expected_control);

                $display("Actual Control   = %b",
                         actual_control);

                $display("Expected Immediate = %h",
                         expected_immediate);

                $display("Actual Immediate   = %h",
                         immediate);

                fail_count = fail_count + 1;
            end
        end
    endtask

    // Main test sequence
    initial begin

        $dumpfile("cpu_control_decode.vcd");
        $dumpvars(0, cpu_control_decode_tb);

        pass_count = 0;
        fail_count = 0;
        instruction = 32'b0;

        $display("--------------------------------------");
        $display(" CONTROL + IMMEDIATE INTEGRATION TEST");
        $display("--------------------------------------");

        // TEST 1: ADDI x1, x0, 10
        check_case(
            32'h00A00093,
            {1'b1,1'b0,1'b0,1'b1,
             5'b00000,3'b000,
             1'b0,1'b0,1'b0,2'b00,1'b0},
            32'h0000000A,
            "ADDI instruction"
        );

        // TEST 2: LW x1, 4(x2)
        check_case(
            32'h00412083,
            {1'b1,1'b1,1'b0,1'b1,
             5'b00000,3'b000,
             1'b0,1'b0,1'b0,2'b01,1'b0},
            32'h00000004,
            "LW instruction"
        );

        // TEST 3: SW x8, 8(x1)
        check_case(
            32'h0080A423,
            {1'b0,1'b0,1'b1,1'b1,
             5'b00000,3'b001,
             1'b0,1'b0,1'b0,2'b00,1'b0},
            32'h00000008,
            "SW instruction"
        );

        // TEST 4: BEQ x1, x2, 8
        check_case(
            32'h00208463,
            {1'b0,1'b0,1'b0,1'b0,
             5'b00001,3'b010,
             1'b1,1'b0,1'b0,2'b00,1'b0},
            32'h00000008,
            "BEQ instruction"
        );

        // TEST 5: LUI x3, 0x12345
        check_case(
            32'h123451B7,
            {1'b1,1'b0,1'b0,1'b0,
             5'b00000,3'b011,
             1'b0,1'b0,1'b0,2'b11,1'b0},
            32'h12345000,
            "LUI instruction"
        );

        // TEST 6: JAL x1, 8
        check_case(
            32'h008000EF,
            {1'b1,1'b0,1'b0,1'b0,
             5'b00000,3'b100,
             1'b0,1'b1,1'b0,2'b10,1'b0},
            32'h00000008,
            "JAL instruction"
        );

        // TEST 7: Invalid opcode
        check_case(
            32'h00000000,
            {1'b0,1'b0,1'b0,1'b0,
             5'b00000,3'b000,
             1'b0,1'b0,1'b0,2'b00,1'b1},
            32'h00000000,
            "Invalid instruction"
        );

        // Final report
        $display("--------------------------------------");
        $display("TOTAL TESTS : %0d",
                 pass_count + fail_count);

        $display("PASSED      : %0d", pass_count);
        $display("FAILED      : %0d", fail_count);
        $display("--------------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule