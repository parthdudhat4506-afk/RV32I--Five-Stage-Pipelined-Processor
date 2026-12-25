`timescale 1ns/1ps

module alu_operand_a_mux_tb;

reg [31:0] read_data1;
reg [31:0] pc;
reg alu_a_src;

wire [31:0] alu_operand_a;

integer pass_count = 0;
integer fail_count = 0;

alu_operand_a_mux DUT (
    .read_data1(read_data1),
    .pc(pc),
    .alu_a_src(alu_a_src),
    .alu_operand_a(alu_operand_a)
);

task check_result;
    input [31:0] expected;
    begin
        #10;
        if (alu_operand_a === expected) begin
            $display("PASS");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Expected=%h Actual=%h",
                     expected, alu_operand_a);
            fail_count = fail_count + 1;
        end
    end
endtask

initial begin

    $dumpfile("alu_operand_a_mux.vcd");
    $dumpvars(0, alu_operand_a_mux_tb);

    read_data1 = 32'd10;
    pc = 32'd100;

    alu_a_src = 0;
    check_result(32'd10);

    alu_a_src = 1;
    check_result(32'd100);

    read_data1 = 32'd500;
    pc = 32'd1000;

    alu_a_src = 0;
    check_result(32'd500);

    alu_a_src = 1;
    check_result(32'd1000);

    $display("-------------------------");
    $display("PASS = %0d", pass_count);
    $display("FAIL = %0d", fail_count);
    $display("-------------------------");

    $finish;
end

endmodule