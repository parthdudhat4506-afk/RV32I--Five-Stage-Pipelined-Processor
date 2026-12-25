`timescale 1ns/1ps

module pipeline_id_ex_stage_tb;

    reg clk, reset, stall, flush;

    reg [31:0] pc_in, pc_plus4_in;
    reg [31:0] read_data1_in, read_data2_in, immediate_in;

    reg [4:0] rs1_in, rs2_in, rd_in;
    reg [2:0] funct3_in;
    reg [6:0] funct7_in;

    reg reg_write_in, mem_read_in, mem_write_in;
    reg alu_src_in, alu_a_src_in;
    reg [4:0] alu_control_in;
    reg branch_in, jump_in;
    reg [1:0] result_src_in;

    wire [31:0] pc_out, pc_plus4_out;
    wire [31:0] read_data1_out, read_data2_out;
    wire [31:0] immediate_out;

    wire [4:0] rs1_out, rs2_out, rd_out;
    wire [2:0] funct3_out;
    wire [6:0] funct7_out;

    wire reg_write_out, mem_read_out, mem_write_out;
    wire alu_src_out, alu_a_src_out;
    wire [4:0] alu_control_out;
    wire branch_out, jump_out;
    wire [1:0] result_src_out;

    integer pass_count, fail_count;

    pipeline_id_ex_stage DUT (
        .clk(clk),
        .reset(reset),
        .stall(stall),
        .flush(flush),

        .pc_in(pc_in),
        .pc_plus4_in(pc_plus4_in),
        .read_data1_in(read_data1_in),
        .read_data2_in(read_data2_in),
        .immediate_in(immediate_in),

        .rs1_in(rs1_in),
        .rs2_in(rs2_in),
        .rd_in(rd_in),
        .funct3_in(funct3_in),
        .funct7_in(funct7_in),

        .reg_write_in(reg_write_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),
        .alu_src_in(alu_src_in),
        .alu_a_src_in(alu_a_src_in),
        .alu_control_in(alu_control_in),
        .branch_in(branch_in),
        .jump_in(jump_in),
        .result_src_in(result_src_in),

        .pc_out(pc_out),
        .pc_plus4_out(pc_plus4_out),
        .read_data1_out(read_data1_out),
        .read_data2_out(read_data2_out),
        .immediate_out(immediate_out),

        .rs1_out(rs1_out),
        .rs2_out(rs2_out),
        .rd_out(rd_out),
        .funct3_out(funct3_out),
        .funct7_out(funct7_out),

        .reg_write_out(reg_write_out),
        .mem_read_out(mem_read_out),
        .mem_write_out(mem_write_out),
        .alu_src_out(alu_src_out),
        .alu_a_src_out(alu_a_src_out),
        .alu_control_out(alu_control_out),
        .branch_out(branch_out),
        .jump_out(jump_out),
        .result_src_out(result_src_out)
    );

    always #5 clk = ~clk;

    task check;
        input condition;
        input [200*8-1:0] test_name;
        begin
            if (condition) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: %0s", test_name);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("pipeline_id_ex_stage.vcd");
        $dumpvars(0, pipeline_id_ex_stage_tb);

        clk = 0;
        reset = 1;
        stall = 0;
        flush = 0;

        pc_in = 100;
        pc_plus4_in = 104;
        read_data1_in = 25;
        read_data2_in = 15;
        immediate_in = 10;

        rs1_in = 1;
        rs2_in = 2;
        rd_in = 3;

        funct3_in = 0;
        funct7_in = 0;

        reg_write_in = 1;
        mem_read_in = 0;
        mem_write_in = 0;
        alu_src_in = 0;
        alu_a_src_in = 1;
        alu_control_in = 0;
        branch_in = 0;
        jump_in = 0;
        result_src_in = 0;

        pass_count = 0;
        fail_count = 0;

        // Test 1: Reset
        #12;
        check(
            pc_out == 0 &&
            reg_write_out == 0 &&
            alu_a_src_out == 0,
            "Reset"
        );

        reset = 0;

        // Test 2: Normal data transfer
        @(negedge clk);
        #1;
        check(
            pc_out == 100 &&
            pc_plus4_out == 104 &&
            read_data1_out == 25 &&
            read_data2_out == 15,
            "Data Transfer"
        );

        // Test 3: Register address transfer
        check(
            rs1_out == 1 &&
            rs2_out == 2 &&
            rd_out == 3,
            "Register Address Transfer"
        );

        // Test 4: Control signal transfer
        check(
            reg_write_out == 1 &&
            alu_a_src_out == 1,
            "Control Signal Transfer"
        );

        // Test 5: Stall holds previous value
        stall = 1;
        pc_in = 200;
        alu_a_src_in = 0;

        @(negedge clk);
        #1;
        check(
            pc_out == 100 &&
            alu_a_src_out == 1,
            "Stall Hold"
        );

        // Test 6: Flush clears outputs
        stall = 0;
        flush = 1;

        @(negedge clk);
        #1;
        check(
            pc_out == 0 &&
            reg_write_out == 0 &&
            alu_a_src_out == 0,
            "Flush"
        );

        // Test 7: Resume after flush
        flush = 0;
        pc_in = 200;
        pc_plus4_in = 204;
        alu_a_src_in = 1;

        @(negedge clk);
        #1;
        check(
            pc_out == 200 &&
            pc_plus4_out == 204 &&
            alu_a_src_out == 1,
            "Resume After Flush"
        );

        $display("--------------------------------");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule