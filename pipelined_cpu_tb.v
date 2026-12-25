`timescale 1ns/1ps

module pipelined_cpu_tb;

    reg clk;
    reg reset;

    wire [31:0] current_pc;
    wire [31:0] writeback_data;
    wire [4:0] writeback_rd;
    wire writeback_enable;

    integer pass_count;
    integer fail_count;
    integer wb_count;

    pipelined_cpu DUT (
        .clk(clk),
        .reset(reset),
        .current_pc(current_pc),
        .writeback_data(writeback_data),
        .writeback_rd(writeback_rd),
        .writeback_enable(writeback_enable)
    );

    always #5 clk = ~clk;

    // Monitor and verify writeback
    always @(posedge clk) begin
        #1;

        if (!reset && writeback_enable) begin

            // Ignore x0 because it is hardwired to zero
            if (writeback_rd != 5'd0) begin

                wb_count = wb_count + 1;

                $display(
                    "WB #%0d | RD=x%0d | DATA=0x%08h",
                    wb_count,
                    writeback_rd,
                    writeback_data
                );

                case (wb_count)

                    1: begin
                        if (writeback_rd == 5'd3 &&
                            writeback_data == 32'd0) begin
                            $display("PASS: ADD x3");
                            pass_count = pass_count + 1;
                        end else begin
                            $display("FAIL: ADD x3");
                            fail_count = fail_count + 1;
                        end
                    end

                    2: begin
                        if (writeback_rd == 5'd4 &&
                            writeback_data == 32'd0) begin
                            $display("PASS: SUB x4");
                            pass_count = pass_count + 1;
                        end else begin
                            $display("FAIL: SUB x4");
                            fail_count = fail_count + 1;
                        end
                    end

                    3: begin
                        if (writeback_rd == 5'd5 &&
                            writeback_data == 32'd0) begin
                            $display("PASS: AND x5");
                            pass_count = pass_count + 1;
                        end else begin
                            $display("FAIL: AND x5");
                            fail_count = fail_count + 1;
                        end
                    end

                    4: begin
                        if (writeback_rd == 5'd6 &&
                            writeback_data == 32'd0) begin
                            $display("PASS: OR x6");
                            pass_count = pass_count + 1;
                        end else begin
                            $display("FAIL: OR x6");
                            fail_count = fail_count + 1;
                        end
                    end

                    5: begin
                        if (writeback_rd == 5'd7 &&
                            writeback_data == 32'd0) begin
                            $display("PASS: XOR x7");
                            pass_count = pass_count + 1;
                        end else begin
                            $display("FAIL: XOR x7");
                            fail_count = fail_count + 1;
                        end
                    end

                    default: begin
                        $display("INFO: Additional writeback observed");
                    end

                endcase

            end
        end
    end

    initial begin

        $dumpfile("pipelined_cpu_tb.vcd");
        $dumpvars(0, pipelined_cpu_tb);

        clk = 0;
        reset = 1;

        pass_count = 0;
        fail_count = 0;
        wb_count = 0;

        #20;
        reset = 0;

        repeat (20) @(posedge clk);

        #2;

        $display("--------------------------------");
        $display("PIPELINED CPU TEST SUMMARY");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("WRITEBACKS = %0d", wb_count);
        $display("--------------------------------");

        if (pass_count == 5 && fail_count == 0)
            $display("INITIAL ALU PIPELINE TEST PASSED");
        else
            $display("INITIAL ALU PIPELINE TEST FAILED");

        $finish;

    end

endmodule