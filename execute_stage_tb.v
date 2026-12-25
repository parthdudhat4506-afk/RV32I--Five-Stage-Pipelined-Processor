`timescale 1ns/1ps

module execute_stage_tb;

    reg [31:0] pc_in, pc_plus4_in;
    reg [31:0] read_data1_in, read_data2_in;
    reg [31:0] immediate_in;

    reg [4:0] rs1_in, rs2_in, rd_in;

    reg reg_write_in, mem_read_in, mem_write_in;
    reg alu_src_in, alu_a_src_in;
    reg [4:0] alu_control_in;
    reg [1:0] result_src_in;

    reg ex_mem_reg_write, ex_mem_mem_read;
    reg [4:0] ex_mem_rd;
    reg [31:0] ex_mem_alu_result;

    reg mem_wb_reg_write;
    reg [4:0] mem_wb_rd;
    reg [31:0] mem_wb_writeback_data;

    wire [31:0] pc_plus4_out;
    wire [31:0] alu_result_out;
    wire [31:0] store_data_out;
    wire [31:0] immediate_out;
    wire [4:0] rd_out;

    wire reg_write_out, mem_read_out, mem_write_out;
    wire [1:0] result_src_out;
    wire [1:0] forward_a_out, forward_b_out;

    integer pass_count, fail_count;

    execute_stage DUT (
        .pc_in(pc_in),
        .pc_plus4_in(pc_plus4_in),
        .read_data1_in(read_data1_in),
        .read_data2_in(read_data2_in),
        .immediate_in(immediate_in),

        .rs1_in(rs1_in),
        .rs2_in(rs2_in),
        .rd_in(rd_in),

        .reg_write_in(reg_write_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),
        .alu_src_in(alu_src_in),
        .alu_a_src_in(alu_a_src_in),
        .alu_control_in(alu_control_in),
        .result_src_in(result_src_in),

        .ex_mem_reg_write(ex_mem_reg_write),
        .ex_mem_mem_read(ex_mem_mem_read),
        .ex_mem_rd(ex_mem_rd),
        .ex_mem_alu_result(ex_mem_alu_result),

        .mem_wb_reg_write(mem_wb_reg_write),
        .mem_wb_rd(mem_wb_rd),
        .mem_wb_writeback_data(mem_wb_writeback_data),

        .pc_plus4_out(pc_plus4_out),
        .alu_result_out(alu_result_out),
        .store_data_out(store_data_out),
        .immediate_out(immediate_out),
        .rd_out(rd_out),

        .reg_write_out(reg_write_out),
        .mem_read_out(mem_read_out),
        .mem_write_out(mem_write_out),
        .result_src_out(result_src_out),

        .forward_a_out(forward_a_out),
        .forward_b_out(forward_b_out)
    );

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

    initial begin

        $dumpfile("execute_stage.vcd");
        $dumpvars(0, execute_stage_tb);

        pass_count = 0;
        fail_count = 0;

        // Default inputs
        pc_in = 100;
        pc_plus4_in = 104;

        read_data1_in = 20;
        read_data2_in = 10;
        immediate_in = 5;

        rs1_in = 1;
        rs2_in = 2;
        rd_in = 3;

        reg_write_in = 1;
        mem_read_in = 0;
        mem_write_in = 0;

        alu_src_in = 0;
        alu_a_src_in = 0;
        alu_control_in = 5'b00000;
        result_src_in = 2'b00;

        ex_mem_reg_write = 0;
        ex_mem_mem_read = 0;
        ex_mem_rd = 0;
        ex_mem_alu_result = 0;

        mem_wb_reg_write = 0;
        mem_wb_rd = 0;
        mem_wb_writeback_data = 0;

        #10;

        // Test 1: Normal ALU ADD
        check(alu_result_out == 30,
              "Normal ALU ADD");

        // Test 2: EX/MEM forwarding to A
        ex_mem_reg_write = 1;
        ex_mem_rd = 1;
        ex_mem_alu_result = 50;

        #10;
        check(
            forward_a_out == 2'b10 &&
            alu_result_out == 60,
            "EX/MEM Forwarding A"
        );

        // Test 3: EX/MEM forwarding to B
        ex_mem_rd = 2;
        ex_mem_alu_result = 40;

        #10;
        check(
            forward_b_out == 2'b10 &&
            alu_result_out == 60,
            "EX/MEM Forwarding B"
        );

        // Test 4: MEM/WB forwarding
        ex_mem_reg_write = 0;
        mem_wb_reg_write = 1;
        mem_wb_rd = 1;
        mem_wb_writeback_data = 70;

        #10;
        check(
            forward_a_out == 2'b01 &&
            alu_result_out == 80,
            "MEM/WB Forwarding A"
        );

        // Test 5: Immediate operand
        mem_wb_reg_write = 0;
        alu_src_in = 1;
        alu_control_in = 5'b00000;
        read_data1_in = 20;
        immediate_in = 15;

        #10;
        check(alu_result_out == 35,
              "Immediate Operand");

        // Test 6: AUIPC operation
        alu_a_src_in = 1;
        pc_in = 100;
        immediate_in = 20;

        #10;
        check(alu_result_out == 120,
              "AUIPC Operand Selection");

        // Test 7: Store data forwarding
        alu_a_src_in = 0;
        alu_src_in = 0;
        ex_mem_reg_write = 1;
        ex_mem_rd = 2;
        ex_mem_alu_result = 99;

        #10;
        check(store_data_out == 99,
              "Store Data Forwarding");

        // Test 8: Pipeline control outputs
        check(
            reg_write_out == 1 &&
            mem_read_out == 0 &&
            mem_write_out == 0 &&
            rd_out == 3 &&
            pc_plus4_out == 104,
            "Pipeline Control Transfer"
        );

        $display("--------------------------------");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule