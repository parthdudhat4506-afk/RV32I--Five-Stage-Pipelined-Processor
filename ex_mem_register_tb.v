`timescale 1ns/1ps

module ex_mem_register_tb;

    reg clk, reset, stall, flush;

    reg [31:0] pc_plus4_in;
    reg [31:0] alu_result_in;
    reg [31:0] store_data_in;
    reg [31:0] immediate_in;
    reg [4:0] rd_in;

    reg reg_write_in;
    reg mem_read_in;
    reg mem_write_in;
    reg [1:0] result_src_in;

    wire [31:0] pc_plus4_out;
    wire [31:0] alu_result_out;
    wire [31:0] store_data_out;
    wire [31:0] immediate_out;
    wire [4:0] rd_out;

    wire reg_write_out;
    wire mem_read_out;
    wire mem_write_out;
    wire [1:0] result_src_out;

    integer pass_count = 0;
    integer fail_count = 0;

    ex_mem_register DUT (
        .clk(clk),
        .reset(reset),
        .stall(stall),
        .flush(flush),

        .pc_plus4_in(pc_plus4_in),
        .alu_result_in(alu_result_in),
        .store_data_in(store_data_in),
        .immediate_in(immediate_in),
        .rd_in(rd_in),

        .reg_write_in(reg_write_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),
        .result_src_in(result_src_in),

        .pc_plus4_out(pc_plus4_out),
        .alu_result_out(alu_result_out),
        .store_data_out(store_data_out),
        .immediate_out(immediate_out),
        .rd_out(rd_out),

        .reg_write_out(reg_write_out),
        .mem_read_out(mem_read_out),
        .mem_write_out(mem_write_out),
        .result_src_out(result_src_out)
    );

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
        store_data_in = 0;
        immediate_in = 0;
        rd_in = 0;

        reg_write_in = 0;
        mem_read_in = 0;
        mem_write_in = 0;
        result_src_in = 0;

        // TEST 1: RESET
        #2 reset = 1;
        #10;

        check(
            pc_plus4_out == 0 &&
            alu_result_out == 0 &&
            store_data_out == 0 &&
            immediate_out == 0 &&
            rd_out == 0 &&
            reg_write_out == 0 &&
            mem_read_out == 0 &&
            mem_write_out == 0 &&
            result_src_out == 0,
            "Reset"
        );

        reset = 0;

        // TEST 2: NORMAL TRANSFER
        @(negedge clk);

        pc_plus4_in = 32'h00000004;
        alu_result_in = 32'h00000020;
        store_data_in = 32'h12345678;
        immediate_in = 32'h00000100;
        rd_in = 5'd5;

        reg_write_in = 1;
        mem_read_in = 1;
        mem_write_in = 0;
        result_src_in = 2'b01;

        @(posedge clk);
        #1;

        check(
            pc_plus4_out == 32'h00000004 &&
            alu_result_out == 32'h00000020 &&
            store_data_out == 32'h12345678 &&
            immediate_out == 32'h00000100 &&
            rd_out == 5'd5 &&
            reg_write_out == 1 &&
            mem_read_out == 1 &&
            mem_write_out == 0 &&
            result_src_out == 2'b01,
            "Normal Transfer"
        );

        // TEST 3: STALL
        @(negedge clk);

        stall = 1;
        alu_result_in = 32'hAAAAAAAA;
        immediate_in = 32'hBBBBBBBB;

        @(posedge clk);
        #1;

        check(
            alu_result_out == 32'h00000020 &&
            immediate_out == 32'h00000100 &&
            rd_out == 5'd5,
            "Stall"
        );

        // TEST 4: FLUSH
        @(negedge clk);

        flush = 1;
        stall = 0;

        @(posedge clk);
        #1;

        check(
            pc_plus4_out == 0 &&
            alu_result_out == 0 &&
            store_data_out == 0 &&
            immediate_out == 0 &&
            rd_out == 0 &&
            reg_write_out == 0 &&
            mem_read_out == 0 &&
            mem_write_out == 0 &&
            result_src_out == 0,
            "Flush"
        );

        // TEST 5: RESUME
        @(negedge clk);

        flush = 0;

        pc_plus4_in = 32'h00000008;
        alu_result_in = 32'h00000030;
        store_data_in = 32'h87654321;
        immediate_in = 32'h00000200;
        rd_in = 5'd10;

        reg_write_in = 1;
        mem_read_in = 0;
        mem_write_in = 1;
        result_src_in = 2'b00;

        @(posedge clk);
        #1;

        check(
            pc_plus4_out == 32'h00000008 &&
            alu_result_out == 32'h00000030 &&
            store_data_out == 32'h87654321 &&
            immediate_out == 32'h00000200 &&
            rd_out == 5'd10 &&
            reg_write_out == 1 &&
            mem_read_out == 0 &&
            mem_write_out == 1 &&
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