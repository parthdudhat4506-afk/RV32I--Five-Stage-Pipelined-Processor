`timescale 1ns/1ps
module single_cycle_cpu_tb;
    reg clk = 0;
    reg reset = 1;
    wire [31:0] pc;
    wire [31:0] instruction;
    wire illegal_instr;
    integer pass_count = 0;
    integer fail_count = 0;
    integer cycle;

    single_cycle_cpu DUT (
        .clk(clk), .reset(reset), .pc(pc),
        .instruction(instruction), .illegal_instr(illegal_instr)
    );

    always #5 clk = ~clk;

    task check_reg;
        input [4:0] reg_num;
        input [31:0] expected;
        input [160*8-1:0] test_name;
        begin
            if (DUT.FRONTEND.RF.registers[reg_num] === expected) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: %0s expected=%h actual=%h", test_name,
                    expected, DUT.FRONTEND.RF.registers[reg_num]);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("single_cycle_cpu.vcd");
        $dumpvars(0, single_cycle_cpu_tb);

        // Hold reset, then seed source registers and one data-memory word.
        #12;
        reset = 0;
        DUT.FRONTEND.RF.registers[1] = 32'h00000100;
        DUT.FRONTEND.RF.registers[2] = 32'h00000005;
        DUT.DATA_MEMORY_STAGE.DMEM.memory[65] = 32'h12345678;

        // Execute instruction-memory entries 0..8.
        for (cycle = 0; cycle < 9; cycle = cycle + 1) begin
            @(posedge clk); #1;
            $display("Cycle %0d PC=%h INSTR=%h", cycle, pc, instruction);
        end

        check_reg(3, 32'h00000105, "ADD x3,x1,x2");
        check_reg(4, 32'h000000FB, "SUB x4,x1,x2");
        check_reg(5, 32'h00000000, "AND x5,x1,x2");
        check_reg(6, 32'h00000105, "OR x6,x1,x2");
        check_reg(7, 32'h00000105, "XOR x7,x1,x2");
        check_reg(8, 32'h12345678, "LW x8,4(x1)");
        check_reg(1, 32'h00000024, "JAL writes PC+4 to x1");

        if (DUT.DATA_MEMORY_STAGE.DMEM.memory[66] === 32'h12345678) begin
            $display("PASS: SW stores x8 at address 0x108");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: SW memory expected=12345678 actual=%h",
                DUT.DATA_MEMORY_STAGE.DMEM.memory[66]);
            fail_count = fail_count + 1;
        end

        $display("------------------------------");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("------------------------------");
        $finish;
    end
endmodule
