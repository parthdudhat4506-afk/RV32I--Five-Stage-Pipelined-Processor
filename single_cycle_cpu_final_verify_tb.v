`timescale 1ns/1ps

module single_cycle_cpu_final_verify_tb;

    reg clk = 0;
    reg reset = 1;

    wire [31:0] pc;
    wire [31:0] instruction;
    wire illegal_instr;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    single_cycle_cpu DUT (
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instruction(instruction),
        .illegal_instr(illegal_instr)
    );

    always #5 clk = ~clk;

    task check_value;
        input [31:0] actual;
        input [31:0] expected;
        input [8*20-1:0] test_name;

        begin
            if (actual === expected) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                         test_name, expected, actual);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("day7_final_cpu.vcd");
        $dumpvars(0, single_cycle_cpu_final_verify_tb);

        // Reset
        @(posedge clk);
        #1;

        // Program initialization
        DUT.FRONTEND.IMEM.memory[0] = 32'h00A00093; // ADDI x1,x0,10
        DUT.FRONTEND.IMEM.memory[1] = 32'h01400113; // ADDI x2,x0,20
        DUT.FRONTEND.IMEM.memory[2] = 32'h002081B3; // ADD x3,x1,x2
        DUT.FRONTEND.IMEM.memory[3] = 32'h40110233; // SUB x4,x2,x1
        DUT.FRONTEND.IMEM.memory[4] = 32'h00302023; // SW x3,0(x0)
        DUT.FRONTEND.IMEM.memory[5] = 32'h00002283; // LW x5,0(x0)

        // Release reset
        @(negedge clk);
        reset = 0;

        // Execute 6 instructions
        for (i = 0; i < 6; i = i + 1) begin
            @(posedge clk);
            #1;
        end

        // Check registers
        check_value(DUT.FRONTEND.RF.registers[1],
                    32'd10, "ADDI x1");

        check_value(DUT.FRONTEND.RF.registers[2],
                    32'd20, "ADDI x2");

        check_value(DUT.FRONTEND.RF.registers[3],
                    32'd30, "ADD x3");

        check_value(DUT.FRONTEND.RF.registers[4],
                    32'd10, "SUB x4");

        check_value(DUT.FRONTEND.RF.registers[5],
                    32'd30, "LW x5");

        // Check memory word 0
        check_value(DUT.DATA_MEMORY_STAGE.DMEM.memory[0],
                    32'd30, "SW memory");

        $display("-----------------------------");
        $display("FINAL CPU VERIFICATION");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("-----------------------------");

        $finish;

    end

endmodule