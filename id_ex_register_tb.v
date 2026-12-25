`timescale 1ns/1ps

module id_ex_register_tb;

    reg clk = 0;
    reg reset = 1;
    reg stall = 0;
    reg flush = 0;

    reg [31:0] pc_in, pc_plus4_in;
    reg [31:0] read_data1_in, read_data2_in, immediate_in;

    reg [4:0] rs1_in, rs2_in, rd_in;
    reg [2:0] funct3_in;
    reg [6:0] funct7_in;

    reg reg_write_in, mem_read_in, mem_write_in, alu_src_in;
    reg [4:0] alu_control_in;
    reg branch_in, jump_in;
    reg [1:0] result_src_in;

    wire [31:0] pc_out, pc_plus4_out;
    wire [31:0] read_data1_out, read_data2_out, immediate_out;

    wire [4:0] rs1_out, rs2_out, rd_out;
    wire [2:0] funct3_out;
    wire [6:0] funct7_out;

    wire reg_write_out, mem_read_out, mem_write_out, alu_src_out;
    wire [4:0] alu_control_out;
    wire branch_out, jump_out;
    wire [1:0] result_src_out;

    integer pass_count = 0;
    integer fail_count = 0;

    id_ex_register DUT (.*);

    always #5 clk = ~clk;

    task check;
        input [31:0] expected_pc;
        input [31:0] expected_data1;
        input [31:0] expected_data2;
        input [31:0] expected_imm;
        input [4:0] expected_rd;
        input expected_reg_write;

        begin
            #1;

            if ((pc_out === expected_pc) &&
                (read_data1_out === expected_data1) &&
                (read_data2_out === expected_data2) &&
                (immediate_out === expected_imm) &&
                (rd_out === expected_rd) &&
                (reg_write_out === expected_reg_write)) begin

                $display("PASS");
                pass_count = pass_count + 1;

            end
            else begin

                $display("FAIL PC=%h RD=%d",
                         pc_out, rd_out);
                fail_count = fail_count + 1;

            end
        end
    endtask

    initial begin

        $dumpfile("id_ex_register.vcd");
        $dumpvars(0, id_ex_register_tb);

        pc_in = 32'h1000;
        pc_plus4_in = 32'h1004;
        read_data1_in = 32'd10;
        read_data2_in = 32'd20;
        immediate_in = 32'd5;

        rs1_in = 1;
        rs2_in = 2;
        rd_in = 3;
        funct3_in = 0;
        funct7_in = 0;

        reg_write_in = 1;
        mem_read_in = 0;
        mem_write_in = 0;
        alu_src_in = 0;
        alu_control_in = 0;
        branch_in = 0;
        jump_in = 0;
        result_src_in = 0;

        // Test 1: Reset
        #12;
        check(0, 0, 0, 0, 0, 0);

        // Test 2: Normal transfer
        @(negedge clk);
        reset = 0;

        @(posedge clk);
        check(32'h1000, 10, 20, 5, 3, 1);

        // Test 3: Stall
        @(negedge clk);
        stall = 1;
        pc_in = 32'h2000;
        rd_in = 5;

        @(posedge clk);
        check(32'h1000, 10, 20, 5, 3, 1);

        // Test 4: Flush
        @(negedge clk);
        stall = 0;
        flush = 1;

        @(posedge clk);
        check(0, 0, 0, 0, 0, 0);

        // Test 5: Resume
        @(negedge clk);
        flush = 0;

        @(posedge clk);
        check(32'h2000, 10, 20, 5, 5, 1);

        $display("-------------------------");
        $display("ID/EX TEST RESULTS");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("-------------------------");

        $finish;

    end

endmodule