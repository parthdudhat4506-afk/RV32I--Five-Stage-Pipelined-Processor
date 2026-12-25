`timescale 1ns/1ps

module instruction_decoder_tb;

    reg [31:0] instruction;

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

    integer pass_count;
    integer fail_count;

    // Device Under Test
    instruction_decoder uut (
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
        .is_J_type(is_J_type)
    );

    // Check instruction format
    task check_type;
        input expected_R;
        input expected_I;
        input expected_S;
        input expected_B;
        input expected_U;
        input expected_J;
        input [8*30:1] test_name;

        begin
            #5;

            if ({is_R_type,is_I_type,is_S_type,
                 is_B_type,is_U_type,is_J_type} ===
                {expected_R,expected_I,expected_S,
                 expected_B,expected_U,expected_J}) begin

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

        instruction = 32'b0;
        pass_count = 0;
        fail_count = 0;

        $dumpfile("instruction_decoder.vcd");
        $dumpvars(0, instruction_decoder_tb);

        $display("================================");
        $display("INSTRUCTION DECODER TEST START");
        $display("================================");

        // TEST 1: R-Type ADD
        instruction = 32'h002081B3;
        check_type(1,0,0,0,0,0,"R-Type ADD");

        // TEST 2: I-Type ADDI
        instruction = 32'h00A00093;
        check_type(0,1,0,0,0,0,"I-Type ADDI");

        // TEST 3: I-Type LW
        instruction = 32'h00412083;
        check_type(0,1,0,0,0,0,"I-Type LW");

        // TEST 4: S-Type SW
        instruction = 32'h0020A223;
        check_type(0,0,1,0,0,0,"S-Type SW");

        // TEST 5: B-Type BEQ
        instruction = 32'h00208463;
        check_type(0,0,0,1,0,0,"B-Type BEQ");

        // TEST 6: U-Type LUI
        instruction = 32'h123451B7;
        check_type(0,0,0,0,1,0,"U-Type LUI");

        // TEST 7: U-Type AUIPC
        instruction = 32'h12345197;
        check_type(0,0,0,0,1,0,"U-Type AUIPC");

        // TEST 8: J-Type JAL
        instruction = 32'h008000EF;
        check_type(0,0,0,0,0,1,"J-Type JAL");

        // TEST 9: I-Type JALR
        instruction = 32'h000080E7;
        check_type(0,1,0,0,0,0,"I-Type JALR");

        // Final result
        $display("================================");
        $display("TESTING COMPLETED");
        $display("TOTAL PASS = %0d",pass_count);
        $display("TOTAL FAIL = %0d",fail_count);
        $display("================================");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;

    end

endmodule