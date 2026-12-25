`timescale 1ns/1ps

module mem_wb_register_tb;

    reg clk, reset, stall, flush;

    reg [31:0] pc_plus4_in;
    reg [31:0] alu_result_in;
    reg [31:0] memory_read_data_in;
    reg [31:0] immediate_in;
    reg [4:0] rd_in;

    reg reg_write_in;
    reg [1:0] result_src_in;

    wire [31:0] pc_plus4_out;
    wire [31:0] alu_result_out;
    wire [31:0] memory_read_data_out;
    wire [31:0] immediate_out;
    wire [4:0] rd_out;

    wire reg_write_out;
    wire [1:0] result_src_out;

    integer pass_count = 0;
    integer fail_count = 0;

    mem_wb_register DUT (.*);

    always #5 clk = ~clk;

    task check;
        input condition;
        input [8*40:1] test_name;
        begin
            if (condition) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 0;
        stall = 0;
        flush = 0;

        pc_plus4_in = 0;
        alu_result_in = 0;
        memory_read_data_in = 0;
        immediate_in = 0;
        rd_in = 0;
        reg_write_in = 0;
        result_src_in = 0;

        // Test 1: Reset
        #2 reset = 1;
        #10;
        check(
            pc_plus4_out == 0 &&
            alu_result_out == 0 &&
            memory_read_data_out == 0 &&
            immediate_out == 0 &&
            rd_out == 0 &&
            reg_write_out == 0 &&
            result_src_out == 0,
            "Reset"
        );

        reset = 0;

        // Test 2: Normal transfer
        @(negedge clk);
        pc_plus4_in = 32'h00000004;
        alu_result_in = 32'h00000040;
        memory_read_data_in = 32'h12345678;
        immediate_in = 32'h00000100;
        rd_in = 5'd8;
        reg_write_in = 1;
        result_src_in = 2'b01;

        @(posedge clk);
        #1;
        check(
            pc_plus4_out == 32'h00000004 &&
            alu_result_out == 32'h00000040 &&
            memory_read_data_out == 32'h12345678 &&
            immediate_out == 32'h00000100 &&
            rd_out == 5'd8 &&
            reg_write_out == 1 &&
            result_src_out == 2'b01,
            "Normal Transfer"
        );

        // Test 3: Stall
        @(negedge clk);
        stall = 1;
        alu_result_in = 32'hAAAAAAAA;
        memory_read_data_in = 32'hBBBBBBBB;

        @(posedge clk);
        #1;
        check(
            alu_result_out == 32'h00000040 &&
            memory_read_data_out == 32'h12345678 &&
            rd_out == 5'd8,
            "Stall"
        );

        // Test 4: Flush
        @(negedge clk);
        stall = 0;
        flush = 1;

        @(posedge clk);
        #1;
        check(
            pc_plus4_out == 0 &&
            alu_result_out == 0 &&
            memory_read_data_out == 0 &&
            immediate_out == 0 &&
            rd_out == 0 &&
            reg_write_out == 0 &&
            result_src_out == 0,
            "Flush"
        );

        // Test 5: Resume
        @(negedge clk);
        flush = 0;
        pc_plus4_in = 32'h00000008;
        alu_result_in = 32'h00000080;
        memory_read_data_in = 32'h87654321;
        immediate_in = 32'h00000200;
        rd_in = 5'd12;
        reg_write_in = 1;
        result_src_in = 2'b00;

        @(posedge clk);
        #1;
        check(
            pc_plus4_out == 32'h00000008 &&
            alu_result_out == 32'h00000080 &&
            memory_read_data_out == 32'h87654321 &&
            immediate_out == 32'h00000200 &&
            rd_out == 5'd12 &&
            reg_write_out == 1 &&
            result_src_out == 2'b00,
            "Resume"
        );

        $display("============================");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("============================");

        $finish;
    end

endmodule