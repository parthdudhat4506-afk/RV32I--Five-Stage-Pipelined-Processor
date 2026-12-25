`timescale 1ns/1ps

module pc_next_selector_tb;

    reg [31:0] pc_plus4;
    reg [31:0] branch_target;
    reg [31:0] jump_target;
    reg [31:0] jalr_target;

    reg [1:0] pc_select;

    wire [31:0] next_pc;

    integer pass_count;
    integer fail_count;

    // Design Under Test
    pc_next_selector uut (
        .pc_plus4(pc_plus4),
        .branch_target(branch_target),
        .jump_target(jump_target),
        .jalr_target(jalr_target),
        .pc_select(pc_select),
        .next_pc(next_pc)
    );

    // Test task
    task check_pc;
        input [31:0] expected_pc;
        input [255:0] test_name;

        begin
            #1;

            if (next_pc === expected_pc) begin
                $display("PASS: %0s | Next PC = %h",
                         test_name, next_pc);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s | Expected = %h | Got = %h",
                         test_name, expected_pc, next_pc);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("pc_next_selector.vcd");
        $dumpvars(0, pc_next_selector_tb);

        pass_count = 0;
        fail_count = 0;

        pc_plus4 = 32'd104;
        branch_target = 32'd120;
        jump_target = 32'd200;
        jalr_target = 32'd300;

        $display("------------------------------------");
        $display(" PC NEXT SELECTOR TESTBENCH");
        $display("------------------------------------");

        // TEST 1: Sequential PC
        pc_select = 2'b00;
        check_pc(32'd104, "Select PC plus 4");

        // TEST 2: Branch target
        pc_select = 2'b01;
        check_pc(32'd120, "Select branch target");

        // TEST 3: Jump target
        pc_select = 2'b10;
        check_pc(32'd200, "Select jump target");

        // TEST 4: JALR target
        pc_select = 2'b11;
        check_pc(32'd300, "Select JALR target");

        // TEST 5: JALR odd address
        jalr_target = 32'd301;
        pc_select = 2'b11;
        check_pc(32'd300, "Clear JALR address bit 0");

        // TEST 6: Large branch address
        branch_target = 32'h80000100;
        pc_select = 2'b01;
        check_pc(32'h80000100, "Large branch address");

        // TEST 7: Large jump address
        jump_target = 32'hFFFFFFFC;
        pc_select = 2'b10;
        check_pc(32'hFFFFFFFC, "Large jump address");

        // TEST 8: Zero address
        pc_plus4 = 32'b0;
        pc_select = 2'b00;
        check_pc(32'b0, "Zero sequential address");

        // TEST 9: JALR odd address
        jalr_target = 32'h00001005;
        pc_select = 2'b11;
        check_pc(32'h00001004, "JALR odd address alignment");

        // Final report
        $display("------------------------------------");
        $display("TOTAL TESTS : %0d",
                 pass_count + fail_count);
        $display("PASSED      : %0d", pass_count);
        $display("FAILED      : %0d", fail_count);
        $display("------------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule