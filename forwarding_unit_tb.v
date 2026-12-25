`timescale 1ns/1ps

module forwarding_unit_tb;

    reg [4:0] id_ex_rs1, id_ex_rs2;
    reg ex_mem_reg_write, mem_wb_reg_write;
    reg [4:0] ex_mem_rd, mem_wb_rd;

    wire [1:0] forward_a, forward_b;

    integer pass_count, fail_count;

    forwarding_unit DUT (
        .id_ex_rs1(id_ex_rs1),
        .id_ex_rs2(id_ex_rs2),

        .ex_mem_reg_write(ex_mem_reg_write),
        .ex_mem_rd(ex_mem_rd),

        .mem_wb_reg_write(mem_wb_reg_write),
        .mem_wb_rd(mem_wb_rd),

        .forward_a(forward_a),
        .forward_b(forward_b)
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

        $dumpfile("forwarding_unit.vcd");
        $dumpvars(0, forwarding_unit_tb);

        pass_count = 0;
        fail_count = 0;

        id_ex_rs1 = 5'd1;
        id_ex_rs2 = 5'd2;
        ex_mem_reg_write = 0;
        ex_mem_rd = 0;
        mem_wb_reg_write = 0;
        mem_wb_rd = 0;

        #10;
        check(forward_a == 2'b00 && forward_b == 2'b00,
              "No Forwarding");

        // EX/MEM forwarding to A
        ex_mem_reg_write = 1;
        ex_mem_rd = 5'd1;

        #10;
        check(forward_a == 2'b10,
              "EX/MEM Forwarding A");

        // EX/MEM forwarding to B
        ex_mem_rd = 5'd2;

        #10;
        check(forward_b == 2'b10,
              "EX/MEM Forwarding B");

        // MEM/WB forwarding to A
        ex_mem_reg_write = 0;
        mem_wb_reg_write = 1;
        mem_wb_rd = 5'd1;

        #10;
        check(forward_a == 2'b01,
              "MEM/WB Forwarding A");

        // MEM/WB forwarding to B
        mem_wb_rd = 5'd2;

        #10;
        check(forward_b == 2'b01,
              "MEM/WB Forwarding B");

        // EX/MEM priority over MEM/WB
        ex_mem_reg_write = 1;
        ex_mem_rd = 5'd1;
        mem_wb_reg_write = 1;
        mem_wb_rd = 5'd1;

        #10;
        check(forward_a == 2'b10,
              "EX/MEM Priority");

        // x0 must never be forwarded
        id_ex_rs1 = 5'd0;
        ex_mem_rd = 5'd0;
        mem_wb_rd = 5'd0;

        #10;
        check(forward_a == 2'b00,
              "No Forwarding From x0");

        // Register write disabled
        id_ex_rs1 = 5'd3;
        ex_mem_rd = 5'd3;
        mem_wb_rd = 5'd3;
        ex_mem_reg_write = 0;
        mem_wb_reg_write = 0;

        #10;
        check(forward_a == 2'b00,
              "Write Disabled");

        $display("------------------------------");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("------------------------------");

        $finish;

    end

endmodule