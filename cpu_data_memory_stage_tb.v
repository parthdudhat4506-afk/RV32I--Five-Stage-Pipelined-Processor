`timescale 1ns/1ps

module cpu_data_memory_stage_tb;

    reg clk;
    reg reset;
    reg mem_read;
    reg mem_write;

    reg [31:0] alu_result;
    reg [31:0] read_data2;

    wire [31:0] memory_read_data;

    integer pass_count;
    integer fail_count;

    // DUT
    cpu_data_memory_stage uut (
        .clk(clk),
        .reset(reset),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_result(alu_result),
        .read_data2(read_data2),
        .memory_read_data(memory_read_data)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Write task
    task write_memory;
        input [31:0] test_address;
        input [31:0] test_data;

        begin
            @(negedge clk);
            alu_result = test_address;
            read_data2 = test_data;
            mem_write = 1;
            mem_read = 0;

            @(posedge clk);
            #1;
            mem_write = 0;
        end
    endtask

    // Read and check task
    task check_memory;
        input [31:0] test_address;
        input [31:0] expected_data;
        input [255:0] test_name;

        begin
            @(negedge clk);
            alu_result = test_address;
            mem_read = 1;
            mem_write = 0;

            #1;

            if (memory_read_data === expected_data) begin
                $display("PASS: %0s | Address=%h | Data=%h",
                         test_name, alu_result, memory_read_data);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected=%h | Got=%h",
                         test_name, expected_data, memory_read_data);
                fail_count = fail_count + 1;
            end

            mem_read = 0;
        end
    endtask

    initial begin

        $dumpfile("cpu_data_memory_stage.vcd");
        $dumpvars(0, cpu_data_memory_stage_tb);

        pass_count = 0;
        fail_count = 0;

        reset = 0;
        mem_read = 0;
        mem_write = 0;
        alu_result = 0;
        read_data2 = 0;

        $display("------------------------------------");
        $display(" CPU DATA MEMORY STAGE TESTBENCH");
        $display("------------------------------------");

        // TEST 1: Reset
        #2;
        reset = 1;
        #1;

        @(negedge clk);
        reset = 0;

        // TEST 2: Store data at address 0
        write_memory(32'h00000000, 32'h12345678);
        check_memory(32'h00000000, 32'h12345678,
                     "Store and load address 0");

        // TEST 3: Store data at address 4
        write_memory(32'h00000004, 32'hAABBCCDD);
        check_memory(32'h00000004, 32'hAABBCCDD,
                     "Store and load address 4");

        // TEST 4: Store data at address 8
        write_memory(32'h00000008, 32'hDEADBEEF);
        check_memory(32'h00000008, 32'hDEADBEEF,
                     "Store and load address 8");

        // TEST 5: Verify previous data
        check_memory(32'h00000000, 32'h12345678,
                     "Verify previous memory data");

        // TEST 6: Overwrite data
        write_memory(32'h00000000, 32'hFFFFFFFF);
        check_memory(32'h00000000, 32'hFFFFFFFF,
                     "Overwrite memory data");

        // TEST 7: Different address
        write_memory(32'h00000020, 32'h55555555);
        check_memory(32'h00000020, 32'h55555555,
                     "Store and load another address");

        // TEST 8: Last memory location
        write_memory(32'h000003FC, 32'hCAFEBABE);
        check_memory(32'h000003FC, 32'hCAFEBABE,
                     "Last memory location");

        // TEST 9: Read disabled
        @(negedge clk);
        mem_read = 0;
        mem_write = 0;
        alu_result = 32'h00000000;
        #1;

        if (memory_read_data === 32'b0) begin
            $display("PASS: Read disabled");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Read disabled");
            fail_count = fail_count + 1;
        end

        // TEST 10: Reset clears memory
        @(negedge clk);
        reset = 1;
        #1;
        alu_result = 32'h00000000;
        mem_read = 1;
        #1;

        if (memory_read_data === 32'b0) begin
            $display("PASS: Reset clears memory");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Reset clears memory");
            fail_count = fail_count + 1;
        end

        // Release reset
        @(negedge clk);
        reset = 0;
        mem_read = 0;

        // TEST 11: Write after reset
        write_memory(32'h00000000, 32'h87654321);
        check_memory(32'h00000000, 32'h87654321,
                     "Write after reset");

        // Final report
        $display("------------------------------------");
        $display("TOTAL TESTS : %0d",
                 pass_count + fail_count);
        $display("PASSED      : %0d", pass_count);
        $display("FAILED      : %0d", fail_count);
        $display("------------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule