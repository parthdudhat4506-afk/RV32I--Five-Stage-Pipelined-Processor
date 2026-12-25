module single_cycle_cpu (
    input wire clk,
    input wire reset,
    output wire [31:0] pc,
    output wire [31:0] instruction,
    output wire illegal_instr
);

    // Frontend signals
    wire [31:0] pc_plus4, read_data1, read_data2;
    wire [6:0] opcode, funct7;
    wire [4:0] rd, rs1, rs2;
    wire [2:0] funct3;
    wire is_R_type, is_I_type, is_S_type, is_B_type, is_U_type, is_J_type;

    // Control and immediate signals
    wire reg_write, mem_read, mem_write, alu_src;
    wire [4:0] alu_control;
    wire [2:0] imm_select;
    wire branch, jump, branch_ne;
    wire [1:0] result_src;
    wire [31:0] immediate;

    // Datapath signals
    wire [31:0] alu_a, alu_b, alu_result;
    wire [31:0] memory_read_data, writeback_data;
    wire [31:0] branch_target, jalr_target, next_pc;
    wire branch_taken;
    wire [1:0] pc_select;
    wire alu_zero, alu_negative, alu_carry, alu_overflow;
    wire is_jalr;
    wire effective_reg_write, effective_mem_read, effective_mem_write;

    assign is_jalr = (opcode == 7'b1100111);

    // Do not allow side effects for illegal instructions
    assign effective_reg_write = reg_write && !illegal_instr;
    assign effective_mem_read  = mem_read  && !illegal_instr;
    assign effective_mem_write = mem_write && !illegal_instr;

    cpu_frontend FRONTEND (
        .clk(clk), .reset(reset),
        .pc_write(1'b1), .next_pc(next_pc),
        .reg_write(effective_reg_write), .write_reg(rd),
        .write_data(writeback_data),
        .pc(pc), .pc_plus4(pc_plus4), .instruction(instruction),
        .opcode(opcode), .rd(rd), .funct3(funct3),
        .rs1(rs1), .rs2(rs2), .funct7(funct7),
        .is_R_type(is_R_type), .is_I_type(is_I_type),
        .is_S_type(is_S_type), .is_B_type(is_B_type),
        .is_U_type(is_U_type), .is_J_type(is_J_type),
        .read_data1(read_data1), .read_data2(read_data2)
    );

    cpu_control_decode CONTROL_DECODE (
        .instruction(instruction), .opcode(opcode),
        .funct3(funct3), .funct7(funct7),
        .reg_write(reg_write), .mem_read(mem_read),
        .mem_write(mem_write), .alu_src(alu_src),
        .alu_control(alu_control), .imm_select(imm_select),
        .branch(branch), .jump(jump), .branch_ne(branch_ne),
        .result_src(result_src), .illegal_instr(illegal_instr),
        .immediate(immediate)
    );

    // Operand A: PC is selected only for AUIPC.
    alu_operand_a_mux ALU_A_MUX (
        .read_data1(read_data1), .pc(pc),
        .alu_a_src(opcode == 7'b0010111), .alu_operand_a(alu_a)
    );

    // Operand B: immediate for I/S/U arithmetic and address calculations.
    assign alu_b = alu_src ? immediate : read_data2;

    alu ALU_UNIT (
        .A(alu_a), .B(alu_b), .ALU_Control(alu_control),
        .CarryIn(1'b0), .Result(alu_result),
        .Zero(alu_zero), .Negative(alu_negative),
        .Carry(alu_carry), .Overflow(alu_overflow)
    );

    cpu_data_memory_stage DATA_MEMORY_STAGE (
        .clk(clk), .reset(reset),
        .mem_read(effective_mem_read),
        .mem_write(effective_mem_write),
        .alu_result(alu_result), .read_data2(read_data2),
        .memory_read_data(memory_read_data)
    );

    writeback_mux WRITEBACK (
        .alu_result(alu_result),
        .memory_read_data(memory_read_data),
        .pc_plus4(pc_plus4), .immediate(immediate),
        .result_src(result_src), .writeback_data(writeback_data)
    );

    branch_unit BRANCH_CHECK (
        .data_a(read_data1), .data_b(read_data2),
        .funct3(funct3), .branch(branch && !illegal_instr),
        .branch_taken(branch_taken)
    );

    branch_target_generator BRANCH_TARGET (
        .pc(pc), .immediate(immediate), .branch_target(branch_target)
    );

    // JALR target is rs1 + I-immediate; selector clears bit zero.
    assign jalr_target = read_data1 + immediate;

    // 00 sequential, 01 conditional branch, 10 JAL, 11 JALR
    assign pc_select = (jump && is_jalr && !illegal_instr) ? 2'b11 :
                       (jump && !is_jalr && !illegal_instr) ? 2'b10 :
                       (branch_taken && !illegal_instr) ? 2'b01 : 2'b00;

    pc_next_selector PC_SELECTOR (
        .pc_plus4(pc_plus4), .branch_target(branch_target),
        .jump_target(branch_target), .jalr_target(jalr_target),
        .pc_select(pc_select), .next_pc(next_pc)
    );

endmodule
