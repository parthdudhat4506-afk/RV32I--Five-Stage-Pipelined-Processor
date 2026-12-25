`timescale 1ns/1ps

module if_id_register_tb;

    reg clk = 0;
    reg reset = 1;
    reg stall = 0;
    reg flush = 0;

    reg [31:0] pc_in;
    reg [31:0] pc_plus4_in;
    reg [31:0] instruction_in;

    wire [31:0] pc_out;
    wire [31:0] pc_plus4_out;
    wire [31:0] instruction_out;

    integer pass_count = 0;
    integer fail_count = 0;

    if_id_register DUT (
        .clk(clk),
        .reset(reset),
        .stall(stall),
        .flush(flush),
        .pc_in(pc_in),
        .pc_plus4_in(pc_plus4_in),
        .instruction_in(instruction_in),
        .pc_out(pc_out),
        .pc_plus4_out(pc_plus4_out),
        .instruction_out(instruction_out)
    );

    always #5 clk = ~clk;

    task check;
        input [31:0] exp_pc;
        input [31:0] exp_pc4;
        input [31:0] exp_instr;

        begin
            #1;
            if ((pc_out === exp_pc) &&
                (pc_plus4_out === exp_pc4) &&
                (instruction_out === exp_instr)) begin
                $display("PASS");
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL PC=%h PC4=%h INST=%h",
                         pc_out, pc_plus4_out, instruction_out);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("if_id_register.vcd");
        $dumpvars(0, if_id_register_tb);

        pc_in = 32'h1000;
        pc_plus4_in = 32'h1004;
        instruction_in = 32'h002081B3;

        // 1. Reset
        #12;
        check(0, 0, 32'h00000013);

        // 2. Normal data transfer
        @(negedge clk);
        reset = 0;

        @(posedge clk);
        check(32'h1000, 32'h1004, 32'h002081B3);

        // 3. Stall
        @(negedge clk);
        stall = 1;
        pc_in = 32'h2000;
        pc_plus4_in = 32'h2004;
        instruction_in = 32'h40208233;

        @(posedge clk);
        check(32'h1000, 32'h1004, 32'h002081B3);

        // 4. Flush
        @(negedge clk);
        stall = 0;
        flush = 1;

        @(posedge clk);
        check(0, 0, 32'h00000013);

        // 5. Resume
        @(negedge clk);
        flush = 0;

        @(posedge clk);
        check(32'h2000, 32'h2004, 32'h40208233);

        $display("-------------------------");
        $display("IF/ID TEST RESULTS");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("-------------------------");

        $finish;

    end

endmodule