`timescale 1ns/1ps

module single_cycle_cpu_verify_tb;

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

    task test_branch;
        input [31:0] branch_instruction;
        input [31:0] value_a;
        input [31:0] value_b;
        input [31:0] expected_pc;
        input [8*20-1:0] test_name;

        begin
            reset = 1;

            @(posedge clk);
            #1;

            // Initialize source registers
            DUT.FRONTEND.RF.registers[1] = value_a;
            DUT.FRONTEND.RF.registers[2] = value_b;

            // Place branch instruction at address 0
            DUT.FRONTEND.IMEM.memory[0] = branch_instruction;

            @(negedge clk);
            reset = 0;

            @(posedge clk);
            #1;

            if (pc === expected_pc) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s Expected PC=%h Actual PC=%h",
                         test_name, expected_pc, pc);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("day7_branch_verify.vcd");
        $dumpvars(0, single_cycle_cpu_verify_tb);

        // BEQ: 5 == 5, branch taken
        test_branch(32'h00208463, 32'd5, 32'd5,
                    32'd8, "BEQ");

        // BNE: 5 != 10, branch taken
        test_branch(32'h00209463, 32'd5, 32'd10,
                    32'd8, "BNE");

        // BLT: -5 < 5, branch taken
        test_branch(32'h0020C463, -32'sd5, 32'd5,
                    32'd8, "BLT");

        // BGE: 10 >= 5, branch taken
        test_branch(32'h0020D463, 32'd10, 32'd5,
                    32'd8, "BGE");

        // BLTU: 5 < 10, branch taken
        test_branch(32'h0020E463, 32'd5, 32'd10,
                    32'd8, "BLTU");

        // BGEU: 10 >= 5, branch taken
        test_branch(32'h0020F463, 32'd10, 32'd5,
                    32'd8, "BGEU");

        $display("-----------------------------");
        $display("DAY 7 BRANCH VERIFICATION");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("-----------------------------");

        $finish;
    end

endmodule