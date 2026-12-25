`timescale 1ns/1ps

module single_cycle_cpu_alu_boundary_tb;

    reg [31:0] A, B;
    reg [4:0] ALU_Control;
    reg CarryIn;

    wire [31:0] Result;
    wire Zero, Negative, Carry, Overflow;

    integer pass_count = 0;
    integer fail_count = 0;

    alu DUT (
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
        input [31:0] expected_result;
        input expected_zero;
        input expected_negative;
        input expected_overflow;
        input [8*25-1:0] test_name;

        begin
            #10;

            if ((Result === expected_result) &&
                (Zero === expected_zero) &&
                (Negative === expected_negative) &&
                (Overflow === expected_overflow)) begin

                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Result=%h Zero=%b Negative=%b Overflow=%b",
                         Result, Zero, Negative, Overflow);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("day7_alu_boundary.vcd");
        $dumpvars(0, single_cycle_cpu_alu_boundary_tb);

        CarryIn = 0;

        // 1. Maximum positive + 1 = minimum negative
        A = 32'h7FFFFFFF;
        B = 32'h00000001;
        ALU_Control = 5'b00000;
        check_result(32'h80000000, 0, 1, 1, "Positive overflow");

        // 2. Minimum negative - 1 = maximum positive
        A = 32'h80000000;
        B = 32'h00000001;
        ALU_Control = 5'b00001;
        check_result(32'h7FFFFFFF, 0, 0, 1, "Negative overflow");

        // 3. Zero result
        A = 32'd25;
        B = 32'd25;
        ALU_Control = 5'b00001;
        check_result(32'h00000000, 1, 0, 0, "Zero result");

        // 4. Negative result
        A = 32'd5;
        B = 32'd10;
        ALU_Control = 5'b00001;
        check_result(32'hFFFFFFFB, 0, 1, 0, "Negative result");

        // 5. Maximum unsigned + 1
        A = 32'hFFFFFFFF;
        B = 32'h00000001;
        ALU_Control = 5'b00000;
        check_result(32'h00000000, 1, 0, 0, "Unsigned carry");

        $display("-----------------------------");
        $display("ALU BOUNDARY VERIFICATION");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("-----------------------------");

        $finish;
    end

endmodule