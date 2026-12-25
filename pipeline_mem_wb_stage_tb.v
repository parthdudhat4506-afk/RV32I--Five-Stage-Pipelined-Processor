`timescale 1ns/1ps

module pipeline_mem_wb_stage_tb;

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

    pipeline_mem_wb_stage DUT (
        .clk(clk),
        .reset(reset),
        .stall(stall),
        .flush(flush),

        .pc_plus4_in(pc_plus4_in),
        .alu_result_in(alu_result_in),
        .memory_read_data_in(memory_read_data_in),
        .immediate_in(immediate_in),

        .rd_in(rd_in),
        .reg_write_in(reg_write_in),
        .result_src_in(result_src_in),

        .pc_plus4_out(pc_plus4_out),
        .alu_result_out(alu_result_out),
        .memory_read_data_out(memory_read_data_out),
        .immediate_out(immediate_out),

        .rd_out(rd_out),
        .reg_write_out(reg_write_out),
        .result_src_out(result_src_out)
    );

    always #5 clk = ~clk;

    task check;
        input condition;
        input [8*40-1:0] test_name;
        begin
            if (condition) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: %0s", test_name);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        stall = 0;
        flush = 0;

        pc_plus4_in = 32'd104;
        alu_result_in = 32'd25;
        memory_read_data_in = 32'd500;
        immediate_in = 32'd1000;
        rd_in = 5'd5;
        reg_write_in = 1;
        result_src_in = 2'b01;

        #12;
        check(pc_plus4_out == 0 && alu_result_out == 0 &&
              memory_read_data_out == 0 && immediate_out == 0 &&
              rd_out == 0 && reg_write_out == 0 &&
              result_src_out == 0, "Reset");

        reset = 0;

        // Test 2: Normal data transfer
        @(posedge clk);
        #1;
        check(pc_plus4_out == 104 && alu_result_out == 25 &&
              memory_read_data_out == 500 && immediate_out == 1000 &&
              rd_out == 5 && reg_write_out == 1 &&
              result_src_out == 2'b01, "Normal transfer");

        // Test 3: Stall should hold previous values
        @(negedge clk);
        stall = 1;
        pc_plus4_in = 200;
        alu_result_in = 300;

        @(posedge clk);
        #1;
        check(pc_plus4_out == 104 && alu_result_out == 25 &&
              rd_out == 5, "Stall hold");

        // Test 4: Flush should clear outputs
        @(negedge clk);
        stall = 0;
        flush = 1;

        @(posedge clk);
        #1;
        check(pc_plus4_out == 0 && alu_result_out == 0 &&
              memory_read_data_out == 0 && immediate_out == 0 &&
              rd_out == 0 && reg_write_out == 0 &&
              result_src_out == 0, "Flush clear");

        // Test 5: Resume after flush
        @(negedge clk);
        flush = 0;
        pc_plus4_in = 32'd204;
        alu_result_in = 32'd400;
        memory_read_data_in = 32'd600;
        immediate_in = 32'd800;
        rd_in = 5'd10;
        reg_write_in = 1;
        result_src_in = 2'b00;

        @(posedge clk);
        #1;
        check(pc_plus4_out == 204 && alu_result_out == 400 &&
              memory_read_data_out == 600 && immediate_out == 800 &&
              rd_out == 10 && reg_write_out == 1 &&
              result_src_out == 2'b00, "Resume after flush");

        $display("-----------------------------");
        $display("PASS = %0d, FAIL = %0d", pass_count, fail_count);
        $finish;
    end

endmodule