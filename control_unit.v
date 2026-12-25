module control_unit (

    input wire [6:0] opcode,
    input wire [2:0] funct3,
    input wire [6:0] funct7,

    // Register control
    output reg reg_write,

    // Memory control
    output reg mem_read,
    output reg mem_write,

    // ALU control
    output reg alu_src,
    output reg [4:0] alu_control,

    // Immediate control
    output reg [2:0] imm_select,

    // Branch and Jump control
    output reg branch,
    output reg jump,
    output reg branch_ne,

    // Write-back selection
    output reg [1:0] result_src,

    // Instruction validation
    output reg illegal_instr

);

    // --------------------------------
    // ALU CONTROL CODES
    // Compatible with our alu.v
    // --------------------------------

    localparam ALU_ADD  = 5'b00000;
    localparam ALU_SUB  = 5'b00001;
    localparam ALU_AND  = 5'b00100;
    localparam ALU_OR   = 5'b00101;
    localparam ALU_XOR  = 5'b00110;
    localparam ALU_SLL  = 5'b01011;
    localparam ALU_SRL  = 5'b01100;
    localparam ALU_SRA  = 5'b01101;
    localparam ALU_SLT  = 5'b10000;
    localparam ALU_SLTU = 5'b10001;

    // --------------------------------
    // IMMEDIATE SELECTION
    // --------------------------------

    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_U = 3'b011;
    localparam IMM_J = 3'b100;

    // --------------------------------
    // RESULT SOURCE
    // --------------------------------

    localparam RESULT_ALU   = 2'b00;
    localparam RESULT_MEM   = 2'b01;
    localparam RESULT_PC4   = 2'b10;
    localparam RESULT_UPPER = 2'b11;


    always @(*) begin

        // Safe default values

        reg_write = 1'b0;

        mem_read = 1'b0;
        mem_write = 1'b0;

        alu_src = 1'b0;
        alu_control = ALU_ADD;

        imm_select = IMM_I;

        branch = 1'b0;
        jump = 1'b0;
        branch_ne = 1'b0;

        result_src = RESULT_ALU;

        illegal_instr = 1'b0;


        case (opcode)

            // =================================
            // R-TYPE INSTRUCTIONS
            // ADD SUB AND OR XOR SLT SLTU
            // SLL SRL SRA
            // =================================

            7'b0110011: begin

                reg_write = 1'b1;
                alu_src = 1'b0;

                case (funct3)

                    // ADD / SUB
                    3'b000: begin

                        if (funct7 == 7'b0000000)
                            alu_control = ALU_ADD;

                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SUB;

                        else
                            illegal_instr = 1'b1;

                    end

                    // SLL
                    3'b001: begin

                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SLL;
                        else
                            illegal_instr = 1'b1;

                    end

                    // SLT
                    3'b010: begin

                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SLT;
                        else
                            illegal_instr = 1'b1;

                    end

                    // SLTU
                    3'b011: begin

                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SLTU;
                        else
                            illegal_instr = 1'b1;

                    end

                    // XOR
                    3'b100: begin

                        if (funct7 == 7'b0000000)
                            alu_control = ALU_XOR;
                        else
                            illegal_instr = 1'b1;

                    end

                    // SRL / SRA
                    3'b101: begin

                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SRL;

                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SRA;

                        else
                            illegal_instr = 1'b1;

                    end

                    // OR
                    3'b110: begin

                        if (funct7 == 7'b0000000)
                            alu_control = ALU_OR;
                        else
                            illegal_instr = 1'b1;

                    end

                    // AND
                    3'b111: begin

                        if (funct7 == 7'b0000000)
                            alu_control = ALU_AND;
                        else
                            illegal_instr = 1'b1;

                    end

                    default: illegal_instr = 1'b1;

                endcase

            end


            // =================================
            // I-TYPE ARITHMETIC
            // ADDI SLTI SLTIU XORI ORI ANDI
            // SLLI SRLI SRAI
            // =================================

            7'b0010011: begin

                reg_write = 1'b1;
                alu_src = 1'b1;
                imm_select = IMM_I;

                case (funct3)

                    3'b000: alu_control = ALU_ADD;

                    3'b010: alu_control = ALU_SLT;

                    3'b011: alu_control = ALU_SLTU;

                    3'b100: alu_control = ALU_XOR;

                    3'b110: alu_control = ALU_OR;

                    3'b111: alu_control = ALU_AND;

                    // SLLI
                    3'b001: begin

                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SLL;
                        else
                            illegal_instr = 1'b1;

                    end

                    // SRLI / SRAI
                    3'b101: begin

                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SRL;

                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SRA;

                        else
                            illegal_instr = 1'b1;

                    end

                    default: illegal_instr = 1'b1;

                endcase

            end


            // =================================
            // LOAD - LW
            // =================================

            7'b0000011: begin

                if (funct3 == 3'b010) begin

                    reg_write = 1'b1;
                    mem_read = 1'b1;

                    alu_src = 1'b1;
                    alu_control = ALU_ADD;

                    imm_select = IMM_I;
                    result_src = RESULT_MEM;

                end

                else begin

                    illegal_instr = 1'b1;

                end

            end


            // =================================
            // STORE - SW
            // =================================

            7'b0100011: begin

                if (funct3 == 3'b010) begin

                    mem_write = 1'b1;

                    alu_src = 1'b1;
                    alu_control = ALU_ADD;

                    imm_select = IMM_S;

                end

                else begin

                    illegal_instr = 1'b1;

                end

            end


            // =================================
            // BRANCH
            // BEQ BNE BLT BGE BLTU BGEU
            // =================================

            7'b1100011: begin

                branch = 1'b1;
                imm_select = IMM_B;

                case (funct3)

                    // BEQ
                    3'b000: begin
                        alu_control = ALU_SUB;
                        branch_ne = 1'b0;
                    end

                    // BNE
                    3'b001: begin
                        alu_control = ALU_SUB;
                        branch_ne = 1'b1;
                    end

                    // BLT
                    3'b100: begin
                        alu_control = ALU_SLT;
                    end

                    // BGE
                    3'b101: begin
                        alu_control = ALU_SLT;
                    end

                    // BLTU
                    3'b110: begin
                        alu_control = ALU_SLTU;
                    end

                    // BGEU
                    3'b111: begin
                        alu_control = ALU_SLTU;
                    end

                    default: illegal_instr = 1'b1;

                endcase

            end


            // =================================
            // LUI
            // =================================

            7'b0110111: begin

                reg_write = 1'b1;

                imm_select = IMM_U;

                result_src = RESULT_UPPER;

            end


            // =================================
            // AUIPC
            // =================================

            7'b0010111: begin

                reg_write = 1'b1;
                alu_src = 1'b1;

                imm_select = IMM_U;

                alu_control = ALU_ADD;

            end


            // =================================
            // JAL
            // =================================

            7'b1101111: begin

                reg_write = 1'b1;
                jump = 1'b1;

                imm_select = IMM_J;

                result_src = RESULT_PC4;

            end


            // =================================
            // JALR
            // =================================

            7'b1100111: begin

                if (funct3 == 3'b000) begin

                    reg_write = 1'b1;
                    jump = 1'b1;

                    alu_src = 1'b1;
                    alu_control = ALU_ADD;

                    imm_select = IMM_I;

                    result_src = RESULT_PC4;

                end

                else begin

                    illegal_instr = 1'b1;

                end

            end


            // =================================
            // INVALID OPCODE
            // =================================

            default: begin

                illegal_instr = 1'b1;

            end

        endcase


        // Disable side effects for illegal instructions

        if (illegal_instr) begin

            reg_write = 1'b0;
            mem_read = 1'b0;
            mem_write = 1'b0;

            branch = 1'b0;
            jump = 1'b0;

            result_src = RESULT_ALU;

        end

    end

endmodule