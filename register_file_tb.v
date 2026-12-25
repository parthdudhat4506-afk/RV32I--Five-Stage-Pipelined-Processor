`timescale 1ns/1ps

module register_file_tb;

    reg clk;
    reg reset;

    reg [4:0] read_reg1;
    reg [4:0] read_reg2;

    reg [4:0] write_reg;
    reg [31:0] write_data;
    reg reg_write;

    wire [31:0] read_data1;
    wire [31:0] read_data2;

    integer i;
    integer pass_count;
    integer fail_count;

    // DUT: Device Under Test
    register_file uut (
        .clk(clk),
        .reset(reset),

        .read_reg1(read_reg1),
        .read_data1(read_data1),

        .read_reg2(read_reg2),
        .read_data2(read_data2),

        .write_reg(write_reg),
        .write_data(write_data),
        .reg_write(reg_write)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    // Task to write data into a register
    task write_register;
        input [4:0] address;
        input [31:0] data;
        begin
            @(negedge clk);
            write_reg = address;
            write_data = data;
            reg_write = 1'b1;

            @(posedge clk);
            #1;

            reg_write = 1'b0;
        end
    endtask

    // Task to check both read ports
    task check_read;
        input [4:0] address1;
        input [31:0] expected1;
        input [4:0] address2;
        input [31:0] expected2;
        begin
            read_reg1 = address1;
            read_reg2 = address2;

            #1;

            if ((read_data1 === expected1) &&
                (read_data2 === expected2)) begin

                $display("PASS: x%0d = %h, x%0d = %h",
                         address1, read_data1,
                         address2, read_data2);

                pass_count = pass_count + 1;
            end
            else begin

                $display("FAIL: x%0d expected %h got %h, x%0d expected %h got %h",
                         address1, expected1, read_data1,
                         address2, expected2, read_data2);

                fail_count = fail_count + 1;
            end
        end
    endtask

    // Main test sequence
    initial begin

        clk = 1'b0;
        reset = 1'b0;

        read_reg1 = 5'd0;
        read_reg2 = 5'd0;

        write_reg = 5'd0;
        write_data = 32'b0;
        reg_write = 1'b0;

        pass_count = 0;
        fail_count = 0;

        $dumpfile("register_file.vcd");
        $dumpvars(0, register_file_tb);

        $display("--------------------------------");
        $display("REGISTER FILE TEST STARTED");
        $display("--------------------------------");

        // TEST 1: Reset all registers
        #2;
        reset = 1'b1;
        #2;
        reset = 1'b0;

        check_read(5'd0, 32'd0, 5'd1, 32'd0);

        // TEST 2: Write and read all registers x1 to x31
        for (i = 1; i < 32; i = i + 1) begin
            write_register(i, i * 100);
            check_read(i, i * 100, 5'd0, 32'd0);
        end

        // TEST 3: Read two registers simultaneously
        check_read(5'd1, 32'd100,
                   5'd2, 32'd200);

        // TEST 4: Attempt to write into x0
        write_register(5'd0, 32'd999);
        check_read(5'd0, 32'd0,
                   5'd1, 32'd100);

        // TEST 5: Write enable disabled
        @(negedge clk);
        write_reg = 5'd5;
        write_data = 32'd9999;
        reg_write = 1'b0;

        @(posedge clk);
        #1;

        check_read(5'd5, 32'd500,
                   5'd0, 32'd0);

        // TEST 6: Reset again
        @(negedge clk);
        reset = 1'b1;
        #1;

        check_read(5'd1, 32'd0,
                   5'd31, 32'd0);

        @(negedge clk);
        reset = 1'b0;

        // Final result
        $display("--------------------------------");
        $display("REGISTER FILE TEST COMPLETED");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("--------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule