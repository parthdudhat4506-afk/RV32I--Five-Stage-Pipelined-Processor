`timescale 1ns/1ps

module pipeline_fetch_stage_tb;

    reg clk;
    reg reset;
    reg pc_write;
    reg [31:0] next_pc;
    reg if_id_stall;
    reg if_id_flush;

    wire [31:0] fetch_pc;
    wire [31:0] if_id_pc;
    wire [31:0] if_id_pc_plus4;
    wire [31:0] if_id_instruction;

    integer pass_count;
    integer fail_count;

    pipeline_fetch_stage DUT (
        .clk(clk),
        .reset(reset),
        .pc_write(pc_write),
        .next_pc(next_pc),
        .if_id_stall(if_id_stall),
        .if_id_flush(if_id_flush),
        .fetch_pc(fetch_pc),
        .if_id_pc(if_id_pc),
        .if_id_pc_plus4(if_id_pc_plus4),
        .if_id_instruction(if_id_instruction)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Test checking task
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

        $dumpfile("pipeline_fetch_stage.vcd");
        $dumpvars(0, pipeline_fetch_stage_tb);

        clk = 0;
        reset = 1;
        pc_write = 1;
        next_pc = 0;
        if_id_stall = 0;
        if_id_flush = 0;

        pass_count = 0;
        fail_count = 0;

        // TEST 1: PC Reset
        #12;
        check(fetch_pc == 32'd0, "PC Reset");

        reset = 0;

        // TEST 2: First IF/ID Transfer
        next_pc = 32'd4;

        @(posedge clk);
        #1;

        check(
            if_id_pc == 32'd0 &&
            if_id_pc_plus4 == 32'd4,
            "First IF/ID Transfer"
        );

        // TEST 3: PC Increment
        next_pc = 32'd8;

        @(posedge clk);
        #1;

        check(fetch_pc == 32'd8, "PC Increment");

        // TEST 4: IF/ID Stall
        if_id_stall = 1;
        pc_write = 0;

        @(posedge clk);
        #1;

        check(if_id_pc == 32'd4, "IF/ID Stall");

        // TEST 5: IF/ID Flush
        if_id_stall = 0;
        if_id_flush = 1;

        @(posedge clk);
        #1;

        check(
            if_id_instruction == 32'h00000013,
            "IF/ID Flush"
        );

        // TEST 6: PC Redirect
        if_id_flush = 0;
        pc_write = 1;
        next_pc = 32'd20;

        @(posedge clk);
        #1;

        check(fetch_pc == 32'd20, "PC Redirect");

        // Final Results
        $display("--------------------------------");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule