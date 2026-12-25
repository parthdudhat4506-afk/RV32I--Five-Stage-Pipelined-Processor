`timescale 1ns/1ps

module pipeline_mem_stage_tb;

    reg clk, reset;
    reg [31:0] alu_result_in;
    reg [31:0] store_data_in;
    reg mem_read_in, mem_write_in;

    wire [31:0] memory_read_data_out;

    integer pass_count = 0;
    integer fail_count = 0;

    pipeline_mem_stage DUT (
        .clk(clk),
        .reset(reset),
        .alu_result_in(alu_result_in),
        .store_data_in(store_data_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),
        .memory_read_data_out(memory_read_data_out)
    );

    always #5 clk = ~clk;

    task check;
        input [31:0] expected;
        input [8*40-1:0] test_name;
        begin
            if (memory_read_data_out === expected) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: %0s | Expected=%h Actual=%h",
                         test_name, expected, memory_read_data_out);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        alu_result_in = 0;
        store_data_in = 0;
        mem_read_in = 0;
        mem_write_in = 0;

        #12 reset = 0;

        // Test 1: Memory should initially contain zero
        mem_read_in = 1;
        alu_result_in = 32'd4;
        #2;
        check(32'd0, "Initial memory value");

        // Test 2: Write data to address 4
        @(negedge clk);
        mem_read_in = 0;
        mem_write_in = 1;
        alu_result_in = 32'd4;
        store_data_in = 32'd123;

        @(posedge clk);
        #1;

        // Test 3: Read back written data
        @(negedge clk);
        mem_write_in = 0;
        mem_read_in = 1;
        #2;
        check(32'd123, "Read written data");

        // Test 4: Write another address
        @(negedge clk);
        mem_read_in = 0;
        mem_write_in = 1;
        alu_result_in = 32'd8;
        store_data_in = 32'd456;

        @(posedge clk);
        #1;

        // Test 5: Read second address
        @(negedge clk);
        mem_write_in = 0;
        mem_read_in = 1;
        alu_result_in = 32'd8;
        #2;
        check(32'd456, "Read second address");

        // Test 6: Read disabled
        mem_read_in = 0;
        mem_write_in = 0;
        #2;
        check(32'd0, "Read disabled");

        $display("-----------------------------");
        $display("PASS = %0d, FAIL = %0d", pass_count, fail_count);
        $finish;
    end

endmodule