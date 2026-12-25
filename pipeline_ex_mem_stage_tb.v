`timescale 1ns/1ps

module pipeline_ex_mem_stage_tb;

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

    integer pass_count, fail_count;

    pipeline_ex_mem_stage DUT (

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
        input [200*8-1:0] test_name;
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

        $dumpfile("pipeline_ex_mem_stage.vcd");
        $dumpvars(0, pipeline_ex_mem_stage_tb);

        clk = 0;
        reset = 1;
        stall = 0;
        flush = 0;

        pc_plus4_in = 104;
        alu_result_in = 35;
        store_data_in = 20;
        immediate_in = 10;
        rd_in = 5;

        reg_write_in = 1;
        mem_read_in = 0;
        mem_write_in = 0;
        result_src_in = 2'b00;

        pass_count = 0;
        fail_count = 0;

        // Test 1: Reset
        #12;
        check(
            pc_plus4_out == 0 &&
            alu_result_out == 0 &&
            reg_write_out == 0,
            "Reset"
        );

        reset = 0;

        // Test 2: Normal transfer
        @(negedge clk);
        #1;
        check(
            pc_plus4_out == 104 &&
            alu_result_out == 35 &&
            store_data_out == 20,
            "Data Transfer"
        );

        // Test 3: Control transfer
        check(
            rd_out == 5 &&
            reg_write_out == 1 &&
            mem_read_out == 0 &&
            mem_write_out == 0 &&
            result_src_out == 2'b00,
            "Control Signal Transfer"
        );

        // Test 4: Stall
        stall = 1;
        alu_result_in = 99;

        @(negedge clk);
        #1;
        check(alu_result_out == 35, "Stall");

        // Test 5: Flush
        stall = 0;
        flush = 1;

        @(negedge clk);
        #1;
        check(
            alu_result_out == 0 &&
            rd_out == 0 &&
            reg_write_out == 0 &&
            mem_read_out == 0 &&
            mem_write_out == 0,
            "Flush"
        );

        // Test 6: Resume
        flush = 0;
        alu_result_in = 75;
        rd_in = 7;

        @(negedge clk);
        #1;
        check(
            alu_result_out == 75 &&
            rd_out == 7,
            "Resume After Flush"
        );

        $display("--------------------------------");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule