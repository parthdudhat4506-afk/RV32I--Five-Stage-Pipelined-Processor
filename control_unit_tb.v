`timescale 1ns/1ps

module control_unit_tb;

    reg [6:0] opcode;
    reg [2:0] funct3;
    reg [6:0] funct7;

    wire reg_write;
    wire mem_read;
    wire mem_write;
    wire alu_src;
    wire [4:0] alu_control;
    wire [2:0] imm_select;
    wire branch;
    wire jump;
    wire branch_ne;
    wire [1:0] result_src;
    wire illegal_instr;

    integer pass_count;
    integer fail_count;

    // Device Under Test
    control_unit uut (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),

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

        .illegal_instr(illegal_instr)
    );

    // Task to verify all control outputs
    task check_control;

        input expected_reg_write;
        input expected_mem_read;
        input expected_mem_write;
        input expected_alu_src;
        input [4:0] expected_alu_control;
        input [2:0] expected_imm_select;
        input expected_branch;
        input expected_jump;
        input expected_branch_ne;
        input [1:0] expected_result_src;
        input expected_illegal;

        input [8*40:1] test_name;

        begin

            #5;

            if (
                reg_write === expected_reg_write &&
                mem_read === expected_mem_read &&
                mem_write === expected_mem_write &&
                alu_src === expected_alu_src &&
                alu_control === expected_alu_control &&
                imm_select === expected_imm_select &&
                branch === expected_branch &&
                jump === expected_jump &&
                branch_ne === expected_branch_ne &&
                result_src === expected_result_src &&
                illegal_instr === expected_illegal
            ) begin

                $display("PASS: %0s", test_name);

                pass_count = pass_count + 1;

            end

            else begin

                $display("FAIL: %0s", test_name);

                $display("Expected: RW=%b MR=%b MW=%b AS=%b ALU=%b IMM=%b BR=%b JP=%b BNE=%b RS=%b ILL=%b",
                    expected_reg_write,
                    expected_mem_read,
                    expected_mem_write,
                    expected_alu_src,
                    expected_alu_control,
                    expected_imm_select,
                    expected_branch,
                    expected_jump,
                    expected_branch_ne,
                    expected_result_src,
                    expected_illegal
                );

                $display("Actual:   RW=%b MR=%b MW=%b AS=%b ALU=%b IMM=%b BR=%b JP=%b BNE=%b RS=%b ILL=%b",
                    reg_write,
                    mem_read,
                    mem_write,
                    alu_src,
                    alu_control,
                    imm_select,
                    branch,
                    jump,
                    branch_ne,
                    result_src,
                    illegal_instr
                );

                fail_count = fail_count + 1;

            end

        end

    endtask


    initial begin

        opcode = 7'b0;
        funct3 = 3'b0;
        funct7 = 7'b0;

        pass_count = 0;
        fail_count = 0;

        $dumpfile("control_unit.vcd");
        $dumpvars(0, control_unit_tb);

        $display("========================================");
        $display("CONTROL UNIT VERIFICATION STARTED");
        $display("========================================");


        // =====================================
        // R-TYPE TESTS
        // =====================================

        // 1. ADD
        opcode = 7'b0110011;
        funct3 = 3'b000;
        funct7 = 7'b0000000;

        check_control(1,0,0,0,5'b00000,3'b000,0,0,0,2'b00,0,"R-Type ADD");


        // 2. SUB
        funct7 = 7'b0100000;

        check_control(1,0,0,0,5'b00001,3'b000,0,0,0,2'b00,0,"R-Type SUB");


        // 3. SLL
        funct3 = 3'b001;
        funct7 = 7'b0000000;

        check_control(1,0,0,0,5'b01011,3'b000,0,0,0,2'b00,0,"R-Type SLL");


        // 4. SLT
        funct3 = 3'b010;

        check_control(1,0,0,0,5'b10000,3'b000,0,0,0,2'b00,0,"R-Type SLT");


        // 5. SLTU
        funct3 = 3'b011;

        check_control(1,0,0,0,5'b10001,3'b000,0,0,0,2'b00,0,"R-Type SLTU");


        // 6. XOR
        funct3 = 3'b100;

        check_control(1,0,0,0,5'b00110,3'b000,0,0,0,2'b00,0,"R-Type XOR");


        // 7. SRL
        funct3 = 3'b101;
        funct7 = 7'b0000000;

        check_control(1,0,0,0,5'b01100,3'b000,0,0,0,2'b00,0,"R-Type SRL");


        // 8. SRA
        funct7 = 7'b0100000;

        check_control(1,0,0,0,5'b01101,3'b000,0,0,0,2'b00,0,"R-Type SRA");


        // 9. OR
        funct3 = 3'b110;
        funct7 = 7'b0000000;

        check_control(1,0,0,0,5'b00101,3'b000,0,0,0,2'b00,0,"R-Type OR");


        // 10. AND
        funct3 = 3'b111;

        check_control(1,0,0,0,5'b00100,3'b000,0,0,0,2'b00,0,"R-Type AND");


        // =====================================
        // I-TYPE TESTS
        // =====================================

        opcode = 7'b0010011;
        funct7 = 7'b0000000;

        // 11. ADDI
        funct3 = 3'b000;

        check_control(1,0,0,1,5'b00000,3'b000,0,0,0,2'b00,0,"I-Type ADDI");


        // 12. SLTI
        funct3 = 3'b010;

        check_control(1,0,0,1,5'b10000,3'b000,0,0,0,2'b00,0,"I-Type SLTI");


        // 13. SLTIU
        funct3 = 3'b011;

        check_control(1,0,0,1,5'b10001,3'b000,0,0,0,2'b00,0,"I-Type SLTIU");


        // 14. XORI
        funct3 = 3'b100;

        check_control(1,0,0,1,5'b00110,3'b000,0,0,0,2'b00,0,"I-Type XORI");


        // 15. ORI
        funct3 = 3'b110;

        check_control(1,0,0,1,5'b00101,3'b000,0,0,0,2'b00,0,"I-Type ORI");


        // 16. ANDI
        funct3 = 3'b111;

        check_control(1,0,0,1,5'b00100,3'b000,0,0,0,2'b00,0,"I-Type ANDI");


        // 17. SLLI
        funct3 = 3'b001;

        check_control(1,0,0,1,5'b01011,3'b000,0,0,0,2'b00,0,"I-Type SLLI");


        // 18. SRLI
        funct3 = 3'b101;
        funct7 = 7'b0000000;

        check_control(1,0,0,1,5'b01100,3'b000,0,0,0,2'b00,0,"I-Type SRLI");


        // 19. SRAI
        funct7 = 7'b0100000;

        check_control(1,0,0,1,5'b01101,3'b000,0,0,0,2'b00,0,"I-Type SRAI");


        // =====================================
        // LOAD AND STORE
        // =====================================

        // 20. LW
        opcode = 7'b0000011;
        funct3 = 3'b010;

        check_control(1,1,0,1,5'b00000,3'b000,0,0,0,2'b01,0,"LW");


        // 21. SW
        opcode = 7'b0100011;

        check_control(0,0,1,1,5'b00000,3'b001,0,0,0,2'b00,0,"SW");


        // =====================================
        // BRANCH TESTS
        // =====================================

        opcode = 7'b1100011;

        // 22. BEQ
        funct3 = 3'b000;

        check_control(0,0,0,0,5'b00001,3'b010,1,0,0,2'b00,0,"BEQ");


        // 23. BNE
        funct3 = 3'b001;

        check_control(0,0,0,0,5'b00001,3'b010,1,0,1,2'b00,0,"BNE");


        // 24. BLT
        funct3 = 3'b100;

        check_control(0,0,0,0,5'b10000,3'b010,1,0,0,2'b00,0,"BLT");


        // 25. BGE
        funct3 = 3'b101;

        check_control(0,0,0,0,5'b10000,3'b010,1,0,0,2'b00,0,"BGE");


        // 26. BLTU
        funct3 = 3'b110;

        check_control(0,0,0,0,5'b10001,3'b010,1,0,0,2'b00,0,"BLTU");


        // 27. BGEU
        funct3 = 3'b111;

        check_control(0,0,0,0,5'b10001,3'b010,1,0,0,2'b00,0,"BGEU");


        // =====================================
        // U-TYPE TESTS
        // =====================================

        // 28. LUI
        opcode = 7'b0110111;

        check_control(1,0,0,0,5'b00000,3'b011,0,0,0,2'b11,0,"LUI");


        // 29. AUIPC
        opcode = 7'b0010111;

        check_control(1,0,0,1,5'b00000,3'b011,0,0,0,2'b00,0,"AUIPC");


        // =====================================
        // JUMP TESTS
        // =====================================

        // 30. JAL
        opcode = 7'b1101111;

        check_control(1,0,0,0,5'b00000,3'b100,0,1,0,2'b10,0,"JAL");


        // 31. JALR
        opcode = 7'b1100111;
        funct3 = 3'b000;

        check_control(1,0,0,1,5'b00000,3'b000,0,1,0,2'b10,0,"JALR");


        // =====================================
        // INVALID INSTRUCTION TESTS
        // =====================================

        // 32. Invalid opcode
        opcode = 7'b1111111;
        funct3 = 3'b000;
        funct7 = 7'b0000000;

        check_control(0,0,0,0,5'b00000,3'b000,0,0,0,2'b00,1,"Invalid Opcode");


        // 33. Invalid R-Type funct7
        opcode = 7'b0110011;
        funct3 = 3'b000;
        funct7 = 7'b1111111;

        check_control(0,0,0,0,5'b00000,3'b000,0,0,0,2'b00,1,"Invalid R-Type funct7");


        // 34. Invalid I-Type shift
        opcode = 7'b0010011;
        funct3 = 3'b101;
        funct7 = 7'b1111111;

        check_control(0,0,0,1,5'b00000,3'b000,0,0,0,2'b00,1,"Invalid I-Type shift");


        // 35. Invalid LW funct3
        opcode = 7'b0000011;
        funct3 = 3'b000;

        check_control(0,0,0,0,5'b00000,3'b000,0,0,0,2'b00,1,"Invalid LW");


        // 36. Invalid SW funct3
        opcode = 7'b0100011;
        funct3 = 3'b001;

        check_control(0,0,0,0,5'b00000,3'b000,0,0,0,2'b00,1,"Invalid SW");


        // 37. Invalid Branch funct3
        opcode = 7'b1100011;
        funct3 = 3'b010;

        check_control(0,0,0,0,5'b00000,3'b010,0,0,0,2'b00,1,"Invalid Branch");


        // 38. Invalid JALR funct3
        opcode = 7'b1100111;
        funct3 = 3'b001;

        check_control(0,0,0,0,5'b00000,3'b000,0,0,0,2'b00,1,"Invalid JALR");


        // =====================================
        // FINAL RESULT
        // =====================================

        $display("========================================");
        $display("CONTROL UNIT VERIFICATION COMPLETED");
        $display("TOTAL PASS = %0d", pass_count);
        $display("TOTAL FAIL = %0d", fail_count);
        $display("========================================");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;

    end

endmodule