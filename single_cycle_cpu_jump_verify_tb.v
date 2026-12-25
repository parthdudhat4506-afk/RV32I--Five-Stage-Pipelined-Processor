`timescale 1ns/1ps

module single_cycle_cpu_jump_verify_tb;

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

    initial begin

        $dumpfile("day7_jump_verify.vcd");
        $dumpvars(0, single_cycle_cpu_jump_verify_tb);

        // Reset CPU
        @(posedge clk);
        #1;

        // JAL x5, +8
        // Expected PC = 8
        // Expected x5 = 4
        DUT.FRONTEND.IMEM.memory[0] = 32'h008002EF;

        @(negedge clk);
        reset = 0;

        @(posedge clk);
        #1;

        if (pc === 32'd8) begin
            $display("PASS: JAL target");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: JAL target, PC=%h", pc);
            fail_count = fail_count + 1;
        end

        if (DUT.FRONTEND.RF.registers[5] === 32'd4) begin
            $display("PASS: JAL return address");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: JAL return address, x5=%h",
                DUT.FRONTEND.RF.registers[5]);
            fail_count = fail_count + 1;
        end

        // Reset for JALR test
        reset = 1;
        @(posedge clk);
        #1;

        // rs1 = 20
        DUT.FRONTEND.RF.registers[1] = 32'd20;

        // JALR x6, 1(x1)
        // Target = (20 + 1) & ~1 = 20
        DUT.FRONTEND.IMEM.memory[0] = 32'h00108367;

        @(negedge clk);
        reset = 0;

        @(posedge clk);
        #1;

        if (pc === 32'd20) begin
            $display("PASS: JALR target bit 0 cleared");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: JALR target, PC=%h", pc);
            fail_count = fail_count + 1;
        end

        if (DUT.FRONTEND.RF.registers[6] === 32'd4) begin
            $display("PASS: JALR return address");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: JALR return address, x6=%h",
                DUT.FRONTEND.RF.registers[6]);
            fail_count = fail_count + 1;
        end

        $display("-----------------------------");
        $display("DAY 7 JUMP VERIFICATION");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("-----------------------------");

        $finish;
    end

endmodule