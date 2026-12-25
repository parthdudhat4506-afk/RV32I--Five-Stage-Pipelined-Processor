`timescale 1ns/1ps

module load_use_hazard_tb;

    reg clk;
    reg reset;

    wire [31:0] current_pc;
    wire [31:0] writeback_data;
    wire [4:0] writeback_rd;
    wire writeback_enable;

    integer hazard_count;
    integer check_count;
    integer fail_count;

    reg hazard_seen;

    pipelined_cpu DUT (
        .clk(clk),
        .reset(reset),
        .current_pc(current_pc),
        .writeback_data(writeback_data),
        .writeback_rd(writeback_rd),
        .writeback_enable(writeback_enable)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Observe hazard control signals
    always @(negedge clk) begin

        if (!reset) begin

            if (DUT.hazard_detected) begin

                hazard_count = hazard_count + 1;
                hazard_seen = 1'b1;

                $display("--------------------------------");
                $display("LOAD-USE HAZARD DETECTED");
                $display("PC = %h", current_pc);
                $display("PC Write       = %b",
                         DUT.hazard_pc_write);
                $display("IF/ID Write    = %b",
                         DUT.hazard_if_id_write);
                $display("ID/EX Flush    = %b",
                         DUT.hazard_id_ex_flush);

                check_count = check_count + 1;

                if (
                    DUT.hazard_pc_write == 1'b0 &&
                    DUT.hazard_if_id_write == 1'b0 &&
                    DUT.hazard_id_ex_flush == 1'b1
                ) begin
                    $display("PASS: Stall and bubble controls");
                end
                else begin
                    $display("FAIL: Incorrect hazard controls");
                    fail_count = fail_count + 1;
                end

            end

        end

    end

    initial begin

        $dumpfile("load_use_hazard_tb.vcd");
        $dumpvars(0, load_use_hazard_tb);

        clk = 0;
        reset = 1;

        hazard_count = 0;
        check_count = 0;
        fail_count = 0;
        hazard_seen = 0;

        // Reset CPU
        #20;
        reset = 0;

        // Allow sample program to execute
        repeat (25) @(posedge clk);

        #2;

        $display("--------------------------------");
        $display("LOAD-USE HAZARD TEST SUMMARY");
        $display("Hazards detected = %0d", hazard_count);
        $display("Control checks   = %0d", check_count);
        $display("Failures         = %0d", fail_count);
        $display("--------------------------------");

        if (hazard_seen && fail_count == 0)
            $display("LOAD-USE HAZARD TEST PASSED");
        else
            $display("LOAD-USE HAZARD TEST FAILED");

        $finish;

    end

endmodule