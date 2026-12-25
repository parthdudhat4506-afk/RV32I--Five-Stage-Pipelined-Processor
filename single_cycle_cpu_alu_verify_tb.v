`timescale 1ns/1ps

module single_cycle_cpu_alu_verify_tb;

    reg clk = 0;
    reg reset = 1;

    wire [31:0] pc;
    wire [31:0] instruction;
    wire illegal_instr;

    integer pass_count = 0;
    integer fail_count = 0;

    single_cycle_cpu DUT (
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instruction(instruction),
        .illegal_instr(illegal_instr)
    );

    always #5 clk = ~clk;

    task check_register;
        input [4:0] register_number;
        input [31:0] expected;
        input [8*20-1:0] test_name;

        begin
            #1;
            if (DUT.FRONTEND.RF.registers[register_number]
                === expected) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                    test_name, expected,
                    DUT.FRONTEND.RF.registers[register_number]);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("day7_alu_verify.vcd");
        $dumpvars(0, single_cycle_cpu_alu_verify_tb);

        // Reset
        @(posedge clk);
        #1;

        // Initialize registers
        DUT.FRONTEND.RF.registers[1] = 32'd20;
        DUT.FRONTEND.RF.registers[2] = 32'd10;

        // Program instructions
        DUT.FRONTEND.IMEM.memory[0] = 32'h002081B3; // ADD x3,x1,x2
        DUT.FRONTEND.IMEM.memory[1] = 32'h40208233; // SUB x4,x1,x2
        DUT.FRONTEND.IMEM.memory[2] = 32'h0020F2B3; // AND x5,x1,x2
        DUT.FRONTEND.IMEM.memory[3] = 32'h0020E333; // OR  x6,x1,x2
        DUT.FRONTEND.IMEM.memory[4] = 32'h0020C3B3; // XOR x7,x1,x2
        DUT.FRONTEND.IMEM.memory[5] = 32'h00508413; // ADDI x8,x1,5

        // Release reset
        @(negedge clk);
        reset = 0;

        // ADD: 20 + 10 = 30
        @(posedge clk);
        check_register(5'd3, 32'd30, "ADD");

        // SUB: 20 - 10 = 10
        @(posedge clk);
        check_register(5'd4, 32'd10, "SUB");

        // AND: 20 & 10 = 0
        @(posedge clk);
        check_register(5'd5, 32'd0, "AND");

        // OR: 20 | 10 = 30
        @(posedge clk);
        check_register(5'd6, 32'd30, "OR");

        // XOR: 20 ^ 10 = 30
        @(posedge clk);
        check_register(5'd7, 32'd30, "XOR");

        // ADDI: 20 + 5 = 25
        @(posedge clk);
        check_register(5'd8, 32'd25, "ADDI");

        $display("-----------------------------");
        $display("DAY 7 ALU VERIFICATION");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("-----------------------------");

        $finish;
    end

endmodule