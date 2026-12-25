`timescale 1ns/1ps

module cpu_frontend_tb;

    reg clk;
    reg reset;

    reg pc_write;
    reg [31:0] next_pc;

    reg reg_write;
    reg [4:0] write_reg;
    reg [31:0] write_data;

    wire [31:0] pc;
    wire [31:0] pc_plus4;
    wire [31:0] instruction;

    wire [6:0] opcode;
    wire [4:0] rd;
    wire [2:0] funct3;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [6:0] funct7;

    wire is_R_type;
    wire is_I_type;
    wire is_S_type;
    wire is_B_type;
    wire is_U_type;
    wire is_J_type;

    wire [31:0] read_data1;
    wire [31:0] read_data2;

    integer pass_count;
    integer fail_count;

    // CPU Frontend DUT
    cpu_frontend uut (
        .clk(clk),
        .reset(reset),

        .pc_write(pc_write),
        .next_pc(next_pc),

        .reg_write(reg_write),
        .write_reg(write_reg),
        .write_data(write_data),

        .pc(pc),
        .pc_plus4(pc_plus4),
        .instruction(instruction),

        .opcode(opcode),
        .rd(rd),
        .funct3(funct3),
        .rs1(rs1),
        .rs2(rs2),
        .funct7(funct7),

        .is_R_type(is_R_type),
        .is_I_type(is_I_type),
        .is_S_type(is_S_type),
        .is_B_type(is_B_type),
        .is_U_type(is_U_type),
        .is_J_type(is_J_type),

        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Check task
    task check_value;
        input [31:0] actual;
        input [31:0] expected;
        input [255:0] test_name;

        begin
            if (actual === expected) begin
                $display("PASS: %0s | Value = %h",
                         test_name, actual);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected = %h | Got = %h",
                         test_name, expected, actual);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("cpu_frontend.vcd");
        $dumpvars(0, cpu_frontend_tb);

        pass_count = 0;
        fail_count = 0;

        reset = 0;
        pc_write = 0;
        next_pc = 0;

        reg_write = 0;
        write_reg = 0;
        write_data = 0;

        $display("----------------------------------");
        $display(" CPU FRONTEND TESTBENCH");
        $display("----------------------------------");

        // TEST 1: Reset
        #2;
        reset = 1;
        #1;
        check_value(pc, 32'h00000000, "PC reset");

        // Release reset
        @(negedge clk);
        reset = 0;

        // Write x1 = 10
        reg_write = 1;
        write_reg = 5'd1;
        write_data = 32'd10;

        @(posedge clk);
        #1;

        // Write x2 = 20
        @(negedge clk);
        write_reg = 5'd2;
        write_data = 32'd20;

        @(posedge clk);
        #1;

        reg_write = 0;

        // TEST 2: First instruction fetch
        #1;
        check_value(instruction, 32'h002081B3,
                    "Fetch ADD instruction");

        // TEST 3: Instruction type
        check_value({31'b0, is_R_type}, 32'd1,
                    "Detect R-type instruction");

        // TEST 4: Destination register
        check_value({27'b0, rd}, 32'd3,
                    "Decode destination register");

        // TEST 5: Source register 1
        check_value({27'b0, rs1}, 32'd1,
                    "Decode source register 1");

        // TEST 6: Source register 2
        check_value({27'b0, rs2}, 32'd2,
                    "Decode source register 2");

        // TEST 7: Register 1 data
        check_value(read_data1, 32'd10,
                    "Read register x1");

        // TEST 8: Register 2 data
        check_value(read_data2, 32'd20,
                    "Read register x2");

        // TEST 9: PC + 4
        check_value(pc_plus4, 32'h00000004,
                    "Calculate PC plus 4");

        // TEST 10: Update PC to next instruction
        @(negedge clk);
        pc_write = 1;
        next_pc = 32'h00000004;

        @(posedge clk);
        #1;

        check_value(pc, 32'h00000004,
                    "Update PC to 0x04");

        // TEST 11: Fetch SUB instruction
        check_value(instruction, 32'h40208233,
                    "Fetch SUB instruction");

        // TEST 12: SUB destination register
        check_value({27'b0, rd}, 32'd4,
                    "Decode SUB destination");

        // TEST 13: PC hold
        @(negedge clk);
        pc_write = 0;
        next_pc = 32'h00000020;

        @(posedge clk);
        #1;

        check_value(pc, 32'h00000004,
                    "PC hold condition");

        // TEST 14: Jump address update
        @(negedge clk);
        pc_write = 1;
        next_pc = 32'h00000020;

        @(posedge clk);
        #1;

        check_value(pc, 32'h00000020,
                    "Jump address update");

        // TEST 15: Fetch JAL instruction
        check_value(instruction, 32'h008000EF,
                    "Fetch JAL instruction");

        // TEST 16: Detect J-type
        check_value({31'b0, is_J_type}, 32'd1,
                    "Detect J-type instruction");

        // Final result
        $display("----------------------------------");
        $display("TOTAL TESTS: %0d",
                 pass_count + fail_count);
        $display("PASSED: %0d", pass_count);
        $display("FAILED: %0d", fail_count);
        $display("----------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule