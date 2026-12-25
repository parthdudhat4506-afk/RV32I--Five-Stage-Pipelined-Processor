`timescale 1ns/1ps

module single_cycle_cpu_branch_not_taken_tb;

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

    task check_pc;
        input [31:0] expected;
        input [8*20-1:0] test_name;
        begin
            #1;
            if (pc === expected) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                         test_name, expected, pc);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("day7_branch_not_taken.vcd");
        $dumpvars(0, single_cycle_cpu_branch_not_taken_tb);

        @(posedge clk);
        #1;

        // x1 = 10, x2 = 20
        DUT.FRONTEND.RF.registers[1] = 32'd10;
        DUT.FRONTEND.RF.registers[2] = 32'd20;

        // BEQ x1,x2,+8 : not taken
        DUT.FRONTEND.IMEM.memory[0] = 32'h00208463;

        // BNE x1,x2,+8 : taken
        DUT.FRONTEND.IMEM.memory[1] = 32'h00209463;

        @(negedge clk);
        reset = 0;

        // BEQ not taken: PC = 4
        @(posedge clk);
        check_pc(32'd4, "BEQ not taken");

        // BNE taken: PC = 12
        @(posedge clk);
        check_pc(32'd12, "BNE taken");

        $display("-----------------------------");
        $display("BRANCH NOT-TAKEN VERIFICATION");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("-----------------------------");

        $finish;
    end

endmodule