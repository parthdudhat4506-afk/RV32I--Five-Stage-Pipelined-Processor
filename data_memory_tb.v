`timescale 1ns/1ps

module data_memory_tb;

    reg clk;
    reg reset;
    reg mem_read;
    reg mem_write;

    reg [31:0] address;
    reg [31:0] write_data;

    wire [31:0] read_data;

    integer pass_count;
    integer fail_count;

    // Design Under Test
    data_memory uut (
        .clk(clk),
        .reset(reset),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Write task
    task write_word;
        input [31:0] test_address;
        input [31:0] test_data;

        begin
            @(negedge clk);

            address = test_address;
            write_data = test_data;
            mem_write = 1'b1;
            mem_read = 1'b0;

            @(posedge clk);
            #1;

            mem_write = 1'b0;
        end
    endtask

    // Read and check task
    task check_read;
        input [31:0] test_address;
        input [31:0] expected_data;
        input [255:0] test_name;

        begin
            @(negedge clk);

            address = test_address;
            mem_read = 1'b1;
            mem_write = 1'b0;

            #1;

            if (read_data === expected_data) begin
                $display("PASS: %0s | Address=%h | Data=%h",
                         test_name, address, read_data);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Address=%h | Expected=%h | Got=%h",
                         test_name, address,
                         expected_data, read_data);
                fail_count = fail_count + 1;
            end

            mem_read = 1'b0;
        end
    endtask

    // Check that read output is zero
    task check_zero_output;
        input [255:0] test_name;

        begin
            #1;

            if (read_data === 32'b0) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected=00000000 | Got=%h",
                         test_name, read_data);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // Main test sequence
    initial begin

        $dumpfile("data_memory.vcd");
        $dumpvars(0, data_memory_tb);

        pass_count = 0;
        fail_count = 0;

        reset = 0;
        mem_read = 0;
        mem_write = 0;
        address = 0;
        write_data = 0;

        $display("----------------------------------------");
        $display("       DATA MEMORY TESTBENCH");
        $display("----------------------------------------");

        // TEST 1: Reset memory
        #2;
        reset = 1;
        #1;
        address = 32'h00000000;
        mem_read = 1;
        #1;
        check_zero_output("Reset clears memory");

        // Release reset
        @(negedge clk);
        reset = 0;
        mem_read = 0;

        // TEST 2: Write and read first address
        write_word(32'h00000000, 32'h12345678);
        check_read(32'h00000000, 32'h12345678,
                   "Write and read address 0x00");

        // TEST 3: Write and read second address
        write_word(32'h00000004, 32'hAABBCCDD);
        check_read(32'h00000004, 32'hAABBCCDD,
                   "Write and read address 0x04");

        // TEST 4: Write and read third address
        write_word(32'h00000008, 32'hDEADBEEF);
        check_read(32'h00000008, 32'hDEADBEEF,
                   "Write and read address 0x08");

        // TEST 5: Different addresses store different data
        check_read(32'h00000000, 32'h12345678,
                   "Check first address retained data");

        // TEST 6: Check second address retained data
        check_read(32'h00000004, 32'hAABBCCDD,
                   "Check second address retained data");

        // TEST 7: Overwrite existing data
        write_word(32'h00000000, 32'hFFFFFFFF);
        check_read(32'h00000000, 32'hFFFFFFFF,
                   "Overwrite existing data");

        // TEST 8: Write zero
        write_word(32'h0000000C, 32'h00000000);
        check_read(32'h0000000C, 32'h00000000,
                   "Write and read zero");

        // TEST 9: Write all ones
        write_word(32'h00000010, 32'hFFFFFFFF);
        check_read(32'h00000010, 32'hFFFFFFFF,
                   "Write and read all ones");

        // TEST 10: Write disabled
        @(negedge clk);
        address = 32'h00000014;
        write_data = 32'h55555555;
        mem_write = 0;
        mem_read = 0;

        @(posedge clk);
        #1;

        mem_read = 1;
        #1;
        check_zero_output("Write disabled - no data stored");
        mem_read = 0;

        // TEST 11: Read disabled
        address = 32'h00000000;
        mem_read = 0;
        mem_write = 0;
        #1;
        check_zero_output("Read disabled - output zero");

        // TEST 12: Simultaneous read and write disabled
        @(negedge clk);
        address = 32'h00000000;
        write_data = 32'hAAAAAAAA;
        mem_read = 1;
        mem_write = 1;

        @(posedge clk);
        #1;
        check_zero_output("Simultaneous read and write");

        mem_read = 0;
        mem_write = 0;

        // TEST 13: Original data should remain unchanged
        check_read(32'h00000000, 32'hFFFFFFFF,
                   "No write during simultaneous operation");

        // TEST 14: Different data pattern
        write_word(32'h00000020, 32'h0F0F0F0F);
        check_read(32'h00000020, 32'h0F0F0F0F,
                   "Write and read pattern 0F0F0F0F");

        // TEST 15: Last memory location
        write_word(32'h000003FC, 32'hCAFEBABE);
        check_read(32'h000003FC, 32'hCAFEBABE,
                   "Last memory address");

        // TEST 16: Unaligned address maps to same word
        check_read(32'h00000021, 32'h0F0F0F0F,
                   "Unaligned address mapping");

        // TEST 17: Reset clears previously stored data
        @(negedge clk);
        reset = 1;
        #1;

        address = 32'h00000000;
        mem_read = 1;
        mem_write = 0;
        #1;
        check_zero_output("Reset clears previously stored data");

        // TEST 18: Another address cleared by reset
        address = 32'h00000020;
        #1;
        check_zero_output("Reset clears another memory location");

        // Release reset
        @(negedge clk);
        reset = 0;
        mem_read = 0;

        // TEST 19: Write after reset
        write_word(32'h00000000, 32'h87654321);
        check_read(32'h00000000, 32'h87654321,
                   "Write and read after reset");

        // TEST 20: Other memory location remains zero
        check_read(32'h00000004, 32'h00000000,
                   "Other location remains zero");

        // Final report
        $display("----------------------------------------");
        $display("TOTAL TESTS : %0d",
                 pass_count + fail_count);
        $display("PASSED      : %0d", pass_count);
        $display("FAILED      : %0d", fail_count);
        $display("----------------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule