`timescale 1ns/1ps

module load_store_forwarding_tb;

    reg clk;
    reg reset;

    wire [31:0] current_pc;
    wire [31:0] writeback_data;
    wire [4:0] writeback_rd;
    wire writeback_enable;

    integer hazard_count;
    integer store_forward_count;
    integer pass_count;
    integer fail_count;

    pipelined_cpu DUT (
        .clk(clk),
        .reset(reset),
        .current_pc(current_pc),
        .writeback_data(writeback_data),
        .writeback_rd(writeback_rd),
        .writeback_enable(writeback_enable)
    );

    always #5 clk = ~clk;

    // Monitor hazard and store-data forwarding
    always @(negedge clk) begin
        if (!reset) begin

            if (DUT.hazard_detected) begin
                hazard_count = hazard_count + 1;

                $display("LOAD-USE HAZARD DETECTED");
                $display("PC Write    = %b", DUT.hazard_pc_write);
                $display("IF/ID Write = %b", DUT.hazard_if_id_write);
                $display("ID/EX Flush = %b", DUT.hazard_id_ex_flush);
            end

            if (DUT.ex_mem_write &&
                (DUT.ex_rs2 == 5'd8) &&
                (DUT.forward_b == 2'b01)) begin

                store_forward_count = store_forward_count + 1;

                $display("STORE DATA FORWARDED");
                $display("Forwarded Data = %h",
                         DUT.EXECUTE.forwarded_b);
            end
        end
    end

    initial begin

        $dumpfile("load_store_forwarding_tb.vcd");
        $dumpvars(0, load_store_forwarding_tb);

        clk = 0;
        reset = 1;

        hazard_count = 0;
        store_forward_count = 0;
        pass_count = 0;
        fail_count = 0;

        // Reset CPU
        #20;
        reset = 0;

        // Initialize memory word at byte address 4
        #1;
        DUT.MEMORY.MEM.DMEM.memory[1] = 32'h12345678;

        // Allow CPU to execute
        repeat (25) @(posedge clk);

        #2;

        $display("----------------------------------");
        $display("LOAD-STORE FORWARDING TEST");
        $display("----------------------------------");

        $display("Hazards detected = %0d", hazard_count);
        $display("Store forwarding = %0d", store_forward_count);

        $display("Source Memory[1] = %h",
                 DUT.MEMORY.MEM.DMEM.memory[1]);

        $display("Destination Memory[2] = %h",
                 DUT.MEMORY.MEM.DMEM.memory[2]);

        if (hazard_count >= 1 &&
            store_forward_count >= 1 &&
            DUT.MEMORY.MEM.DMEM.memory[2] == 32'h12345678) begin

            pass_count = pass_count + 1;
            $display("PASS: Load-use and forwarding integration");

        end
        else begin

            fail_count = fail_count + 1;
            $display("FAIL: Load-store forwarding integration");

        end

        $display("----------------------------------");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("----------------------------------");

        $finish;

    end

endmodule