`timescale 1ns/1ps

module cpu_alu_stage_tb;

    reg [31:0] read_data1;
    reg [31:0] read_data2;
    reg [31:0] immediate;

    reg alu_src;
    reg [4:0] alu_control;
    reg carry_in;

    wire [31:0] alu_result;

    wire zero;
    wire negative;
    wire carry;
    wire overflow;

    integer pass_count;
    integer fail_count;

    // DUT
    cpu_alu_stage uut (
        .read_data1(read_data1),
        .read_data2(read_data2),
        .immediate(immediate),
        .alu_src(alu_src),
        .alu_control(alu_control),
        .carry_in(carry_in),
        .alu_result(alu_result),
        .zero(zero),
        .negative(negative),
        .carry(carry),
        .overflow(overflow)
    );

    // Check ALU result
    task check_result;
        input [31:0] expected_result;
        input [255:0] test_name;

        begin
            #2;

            if (alu_result === expected_result) begin
                $display("PASS: %0s | Result = %h",
                         test_name, alu_result);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected = %h | Got = %h",
                         test_name, expected_result, alu_result);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // Main test sequence
    initial begin

        $dumpfile("cpu_alu_stage.vcd");
        $dumpvars(0, cpu_alu_stage_tb);

        pass_count = 0;
        fail_count = 0;

        read_data1 = 0;
        read_data2 = 0;
        immediate = 0;
        alu_src = 0;
        alu_control = 0;
        carry_in = 0;

        $display("------------------------------------");
        $display(" CPU ALU STAGE TESTBENCH");
        $display("------------------------------------");

        // TEST 1: ADD register operands
        read_data1 = 32'd10;
        read_data2 = 32'd20;
        alu_src = 0;
        alu_control = 5'b00000;

        check_result(32'd30, "ADD register operands");

        // TEST 2: SUB register operands
        read_data1 = 32'd20;
        read_data2 = 32'd10;
        alu_src = 0;
        alu_control = 5'b00001;

        check_result(32'd10, "SUB register operands");

        // TEST 3: AND
        read_data1 = 32'h0000000A;
        read_data2 = 32'h0000000C;
        alu_src = 0;
        alu_control = 5'b00100;

        check_result(32'h00000008, "AND operation");

        // TEST 4: OR
        read_data1 = 32'h0000000A;
        read_data2 = 32'h0000000C;
        alu_src = 0;
        alu_control = 5'b00101;

        check_result(32'h0000000E, "OR operation");

        // TEST 5: XOR
        read_data1 = 32'h0000000A;
        read_data2 = 32'h0000000C;
        alu_src = 0;
        alu_control = 5'b00110;

        check_result(32'h00000006, "XOR operation");

        // TEST 6: ADD immediate
        read_data1 = 32'd10;
        read_data2 = 32'd100;
        immediate = 32'd5;
        alu_src = 1;
        alu_control = 5'b00000;

        check_result(32'd15, "ADD immediate");

        // TEST 7: SUB immediate
        read_data1 = 32'd10;
        immediate = 32'd5;
        alu_src = 1;
        alu_control = 5'b00001;

        check_result(32'd5, "SUB immediate");

        // TEST 8: Shift left logical
        read_data1 = 32'd3;
        read_data2 = 32'd2;
        alu_src = 0;
        alu_control = 5'b01011;

        check_result(32'd12, "Shift left logical");

        // TEST 9: Shift right logical
        read_data1 = 32'd16;
        read_data2 = 32'd2;
        alu_src = 0;
        alu_control = 5'b01100;

        check_result(32'd4, "Shift right logical");

        // TEST 10: Signed less than
        read_data1 = 32'd10;
        read_data2 = 32'd20;
        alu_src = 0;
        alu_control = 5'b10000;

        check_result(32'd1, "Signed less than");

        // TEST 11: Zero result
        read_data1 = 32'd10;
        read_data2 = 32'd10;
        alu_src = 0;
        alu_control = 5'b00001;

        check_result(32'd0, "Zero result");

        #1;
        if (zero === 1'b1) begin
            $display("PASS: Zero flag");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Zero flag");
            fail_count = fail_count + 1;
        end

        // TEST 12: Negative result
        read_data1 = 32'd5;
        read_data2 = 32'd10;
        alu_src = 0;
        alu_control = 5'b00001;

        check_result(32'hFFFFFFFB, "Negative result");

        #1;
        if (negative === 1'b1) begin
            $display("PASS: Negative flag");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Negative flag");
            fail_count = fail_count + 1;
        end

        // Final report
        $display("------------------------------------");
        $display("TOTAL TESTS : %0d",
                 pass_count + fail_count);
        $display("PASSED      : %0d", pass_count);
        $display("FAILED      : %0d", fail_count);
        $display("------------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule