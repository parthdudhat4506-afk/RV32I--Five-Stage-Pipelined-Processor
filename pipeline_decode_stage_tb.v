`timescale 1ns/1ps

module pipeline_decode_stage_tb;

    reg clk;
    reg reset;
    reg [31:0] instruction;

    reg wb_reg_write;
    reg [4:0] wb_write_reg;
    reg [31:0] wb_write_data;

    wire [6:0] opcode;
    wire [4:0] rd;
    wire [2:0] funct3;
    wire [4:0] rs1, rs2;
    wire [6:0] funct7;

    wire is_R_type, is_I_type;
    wire is_S_type, is_B_type;
    wire is_U_type, is_J_type;

    wire [31:0] read_data1, read_data2;

    wire reg_write, mem_read, mem_write;
    wire alu_src;
    wire [4:0] alu_control;
    wire [2:0] imm_select;
    wire branch, jump, branch_ne;
    wire [1:0] result_src;
    wire [31:0] immediate;
    wire illegal_instr;

    integer pass_count;
    integer fail_count;

    pipeline_decode_stage DUT (
        .clk(clk),
        .reset(reset),
        .instruction(instruction),

        .wb_reg_write(wb_reg_write),
        .wb_write_reg(wb_write_reg),
        .wb_write_data(wb_write_data),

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
        .read_data2(read_data2),

        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .alu_control(alu_control),
        .imm_select(imm_select),
        .branch(branch),
        .jump(jump),
        .branch_ne(branch_ne),
        .result_src(result_src),

        .immediate(immediate),
        .illegal_instr(illegal_instr)
    );

    always #5 clk = ~clk;

    task check;
        input condition;
        input [200*8-1:0] test_name;
        begin
            if (condition) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // Write data into Register File
    task write_register;
        input [4:0] address;
        input [31:0] data;
        begin
            @(negedge clk);
            wb_reg_write = 1;
            wb_write_reg = address;
            wb_write_data = data;

            @(negedge clk);
            wb_reg_write = 0;
        end
    endtask

    initial begin

        $dumpfile("pipeline_decode_stage.vcd");
        $dumpvars(0, pipeline_decode_stage_tb);

        clk = 0;
        reset = 1;

        instruction = 32'h00000013;

        wb_reg_write = 0;
        wb_write_reg = 0;
        wb_write_data = 0;

        pass_count = 0;
        fail_count = 0;

        // Reset
        #12;
        reset = 0;

        // Test 1: Write x1 = 15
        write_register(5'd1, 32'd15);

        // Test 2: Write x2 = 10
        write_register(5'd2, 32'd10);

        // ADD x3, x1, x2
        instruction = 32'h002081B3;
        #1;

        // Test 3: Instruction fields
        check(
            opcode == 7'b0110011 &&
            rd == 5'd3 &&
            rs1 == 5'd1 &&
            rs2 == 5'd2,
            "ADD Instruction Decode"
        );

        // Test 4: Register File read
        check(
            read_data1 == 32'd15 &&
            read_data2 == 32'd10,
            "Register File Read"
        );

        // Test 5: R-type detection
        check(is_R_type == 1'b1, "R-Type Detection");

        // Test 6: ADD control
        check(
            reg_write == 1'b1 &&
            mem_read == 1'b0 &&
            mem_write == 1'b0,
            "ADD Control Signals"
        );

        // ADDI x4, x1, 10
        instruction = 32'h00A08213;
        #1;

        // Test 7: I-type detection
        check(is_I_type == 1'b1, "I-Type Detection");

        // Test 8: Immediate generation
        check(immediate == 32'd10, "ADDI Immediate");

        // Test 9: ALU source
        check(alu_src == 1'b1, "ADDI ALU Source");

        // Test 10: x0 always reads zero
        instruction = 32'h00000013;
        #1;

        check(
            read_data1 == 32'd0,
            "Register x0 Reads Zero"
        );

        // Final result
        $display("--------------------------------");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule