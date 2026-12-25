`timescale 1ns/1ps

module hazard_detection_unit_tb;

    reg id_ex_mem_read;
    reg [4:0] id_ex_rd;

    reg [4:0] if_id_rs1;
    reg [4:0] if_id_rs2;

    wire pc_write;
    wire if_id_write;
    wire id_ex_flush;
    wire hazard_detected;

    integer pass_count;
    integer fail_count;

    hazard_detection_unit DUT (
        .id_ex_mem_read(id_ex_mem_read),
        .id_ex_rd(id_ex_rd),
        .if_id_rs1(if_id_rs1),
        .if_id_rs2(if_id_rs2),
        .pc_write(pc_write),
        .if_id_write(if_id_write),
        .id_ex_flush(id_ex_flush),
        .hazard_detected(hazard_detected)
    );

    task check_result;
        input expected_hazard;
        input [8*40:1] test_name;

        begin
            #10;

            if (
                hazard_detected == expected_hazard &&
                pc_write == !expected_hazard &&
                if_id_write == !expected_hazard &&
                id_ex_flush == expected_hazard
            ) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Hazard=%b PC=%b IF_ID=%b Flush=%b",
                         hazard_detected, pc_write,
                         if_id_write, id_ex_flush);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("hazard_detection_unit_tb.vcd");
        $dumpvars(0, hazard_detection_unit_tb);

        pass_count = 0;
        fail_count = 0;

        // Test 1: No load instruction
        id_ex_mem_read = 0;
        id_ex_rd = 5'd5;
        if_id_rs1 = 5'd5;
        if_id_rs2 = 5'd2;

        check_result(0, "No load instruction");

        // Test 2: Hazard with rs1
        id_ex_mem_read = 1;
        id_ex_rd = 5'd5;
        if_id_rs1 = 5'd5;
        if_id_rs2 = 5'd2;

        check_result(1, "Hazard with rs1");

        // Test 3: Hazard with rs2
        id_ex_mem_read = 1;
        id_ex_rd = 5'd5;
        if_id_rs1 = 5'd1;
        if_id_rs2 = 5'd5;

        check_result(1, "Hazard with rs2");

        // Test 4: No dependency
        id_ex_mem_read = 1;
        id_ex_rd = 5'd5;
        if_id_rs1 = 5'd1;
        if_id_rs2 = 5'd2;

        check_result(0, "No register dependency");

        // Test 5: Destination register is x0
        id_ex_mem_read = 1;
        id_ex_rd = 5'd0;
        if_id_rs1 = 5'd0;
        if_id_rs2 = 5'd2;

        check_result(0, "No hazard with x0");

        // Test 6: No hazard when both sources differ
        id_ex_mem_read = 1;
        id_ex_rd = 5'd10;
        if_id_rs1 = 5'd3;
        if_id_rs2 = 5'd4;

        check_result(0, "Independent instructions");

        // Summary
        $display("--------------------------------");
        $display("HAZARD DETECTION TEST SUMMARY");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("--------------------------------");

        if (pass_count == 6 && fail_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TEST FAILED");

        $finish;

    end

endmodule