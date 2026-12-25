`timescale 1ns/1ps

module writeback_mux_tb;

    reg [31:0] alu_result;
    reg [31:0] memory_read_data;
    reg [31:0] pc_plus4;
    reg [31:0] immediate;

    reg [1:0] result_src;

    wire [31:0] writeback_data;

    integer pass_count;
    integer fail_count;

    // DUT
    writeback_mux uut (
        .alu_result(alu_result),
        .memory_read_data(memory_read_data),
        .pc_plus4(pc_plus4),
        .immediate(immediate),
        .result_src(result_src),
        .writeback_data(writeback_data)
    );

    // Check task
    task check_result;
        input [31:0] expected_data;
        input [255:0] test_name;

        begin
            #1;

            if (writeback_data === expected_data) begin
                $display("PASS: %0s | Output = %h",
                         test_name, writeback_data);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected = %h | Got = %h",
                         test_name, expected_data, writeback_data);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("writeback_mux.vcd");
        $dumpvars(0, writeback_mux_tb);

        pass_count = 0;
        fail_count = 0;

        alu_result = 32'd30;
        memory_read_data = 32'd500;
        pc_plus4 = 32'd104;
        immediate = 32'd1000;
        result_src = 2'b00;

        $display("----------------------------------");
        $display(" WRITEBACK MUX TESTBENCH");
        $display("----------------------------------");

        // TEST 1: Select ALU result
        result_src = 2'b00;
        check_result(32'd30, "Select ALU result");

        // TEST 2: Select Memory data
        result_src = 2'b01;
        check_result(32'd500, "Select Memory data");

        // TEST 3: Select PC + 4
        result_src = 2'b10;
        check_result(32'd104, "Select PC plus 4");

        // TEST 4: Select Immediate
        result_src = 2'b11;
        check_result(32'd1000, "Select Immediate");

        // TEST 5: ALU result with hexadecimal data
        alu_result = 32'hDEADBEEF;
        result_src = 2'b00;
        check_result(32'hDEADBEEF, "ALU hexadecimal result");

        // TEST 6: Memory data with hexadecimal data
        memory_read_data = 32'h12345678;
        result_src = 2'b01;
        check_result(32'h12345678, "Memory hexadecimal result");

        // TEST 7: PC + 4 with large address
        pc_plus4 = 32'h80000004;
        result_src = 2'b10;
        check_result(32'h80000004, "PC plus 4 large address");

        // TEST 8: Zero immediate
        immediate = 32'h00000000;
        result_src = 2'b11;
        check_result(32'h00000000, "Zero immediate");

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