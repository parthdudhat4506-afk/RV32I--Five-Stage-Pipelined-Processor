`timescale 1ns/1ps

module alu_tb;

    reg  [31:0] A, B;
    reg  [4:0] ALU_Control;
    reg CarryIn;

    wire [31:0] Result;
    wire Zero, Negative, Carry, Overflow;

    integer pass_count;
    integer fail_count;

    alu uut (
        .A(A),
        .B(B),
        .ALU_Control(ALU_Control),
        .CarryIn(CarryIn),
        .Result(Result),
        .Zero(Zero),
        .Negative(Negative),
        .Carry(Carry),
        .Overflow(Overflow)
    );

    task check_result;
        input [4:0] operation;
        input [31:0] operand_A, operand_B;
        input carry_input;
        input [31:0] expected_result;

        begin
            A = operand_A;
            B = operand_B;
            CarryIn = carry_input;
            ALU_Control = operation;

            #10;

            if (Result === expected_result) begin
                $display("PASS | OP=%b | RESULT=%h",
                         operation, Result);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL | OP=%b | EXPECTED=%h | ACTUAL=%h",
                         operation, expected_result, Result);
                fail_count = fail_count + 1;
            end
        end
    endtask

    task check_flag;
        input [4:0] operation;
        input [31:0] operand_A, operand_B;
        input carry_input;
        input [2:0] expected_flags;

        begin
            A = operand_A;
            B = operand_B;
            CarryIn = carry_input;
            ALU_Control = operation;

            #10;

            if ({Carry, Overflow, Zero} === expected_flags) begin
                $display("PASS | FLAGS=%b", {Carry, Overflow, Zero});
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL | FLAGS EXPECTED=%b ACTUAL=%b",
                         expected_flags, {Carry, Overflow, Zero});
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        pass_count = 0;
        fail_count = 0;

        $dumpfile("alu_final.vcd");
        $dumpvars(0, alu_tb);

        $display("========== ALU FINAL VERIFICATION ==========");

        // Arithmetic
        check_result(5'b00000, 10, 20, 0, 30);
        check_result(5'b00001, 30, 10, 0, 20);
        check_result(5'b00010, 10, 20, 1, 31);
        check_result(5'b00011, 30, 10, 1, 19);

        // Logical
        check_result(5'b00100, 32'h0F0F0F0F, 32'h00FF00FF, 0, 32'h000F000F);
        check_result(5'b00101, 32'h0F0F0000, 32'h0000FFFF, 0, 32'h0F0FFFFF);
        check_result(5'b00110, 32'hAAAAAAAA, 32'h55555555, 0, 32'hFFFFFFFF);
        check_result(5'b00111, 32'h0000000F, 0, 0, 32'hFFFFFFF0);
        check_result(5'b01000, 32'hFFFFFFFF, 0, 0, 32'hFFFFFFFF);
        check_result(5'b01001, 0, 0, 0, 32'hFFFFFFFF);
        check_result(5'b01010, 32'hAAAAAAAA, 32'h55555555, 0, 0);

        // Shift
        check_result(5'b01011, 1, 4, 0, 16);
        check_result(5'b01011, 32'h80000000, 31, 0, 0);
        check_result(5'b01100, 32'h00000080, 4, 0, 8);
        check_result(5'b01100, 32'h80000000, 31, 0, 1);
        check_result(5'b01101, 32'h80000000, 4, 0, 32'hF8000000);
        check_result(5'b01101, 32'h80000000, 31, 0, 32'hFFFFFFFF);

        // Rotate
        check_result(5'b01110, 32'h12345678, 4, 0, 32'h23456781);
        check_result(5'b01111, 32'h12345678, 4, 0, 32'h81234567);
        check_result(5'b01110, 32'h12345678, 0, 0, 32'h12345678);
        check_result(5'b01111, 32'h12345678, 0, 0, 32'h12345678);

        // Comparison
        check_result(5'b10000, 32'hFFFFFFF0, 5, 0, 1);
        check_result(5'b10001, 32'hFFFFFFF0, 5, 0, 0);
        check_result(5'b10010, 32'hFFFFFFF0, 5, 0, 0);
        check_result(5'b10011, 32'hFFFFFFF0, 5, 0, 1);
        check_result(5'b10100, 25, 25, 0, 1);
        check_result(5'b10101, 25, 30, 0, 1);
        check_result(5'b10110, 32'hFFFFFFF0, 5, 0, 1);
        check_result(5'b10111, 20, 10, 0, 1);

        // Flag tests
        check_flag(5'b00000, 32'hFFFFFFFF, 1, 0, 3'b101);
        check_flag(5'b00001, 15, 15, 0, 3'b101);
        check_flag(5'b00001, 5, 10, 0, 3'b000);
        check_flag(5'b00001, 32'h7FFFFFFF, 32'hFFFFFFFF, 0, 3'b010);

        // Additional corner cases
        check_result(5'b00000, 0, 0, 0, 0);
        check_result(5'b00001, 0, 1, 0, 32'hFFFFFFFF);
        check_result(5'b00010, 32'hFFFFFFFF, 0, 1, 0);
        check_result(5'b00011, 10, 10, 1, 32'hFFFFFFFF);

        // Summary
        $display("============================================");
        $display("TOTAL PASSED = %0d", pass_count);
        $display("TOTAL FAILED = %0d", fail_count);
        $display("TOTAL TESTS  = %0d", pass_count + fail_count);
        $display("============================================");

        $finish;
    end

endmodule