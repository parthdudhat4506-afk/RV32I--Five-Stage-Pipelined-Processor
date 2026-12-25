module pipeline_decode_stage (

    input wire clk,
    input wire reset,

    input wire [31:0] instruction,

    input wire wb_reg_write,
    input wire [4:0] wb_write_reg,
    input wire [31:0] wb_write_data,

    output wire [6:0] opcode,
    output wire [4:0] rd,
    output wire [2:0] funct3,
    output wire [4:0] rs1,
    output wire [4:0] rs2,
    output wire [6:0] funct7,

    output wire is_R_type,
    output wire is_I_type,
    output wire is_S_type,
    output wire is_B_type,
    output wire is_U_type,
    output wire is_J_type,

    output wire [31:0] read_data1,
    output wire [31:0] read_data2,

    output wire reg_write,
    output wire mem_read,
    output wire mem_write,
    output wire alu_src,
    output wire [4:0] alu_control,
    output wire [2:0] imm_select,
    output wire branch,
    output wire jump,
    output wire branch_ne,
    output wire [1:0] result_src,

    output wire [31:0] immediate,
    output wire illegal_instr
);

    // =====================================
    // INTERNAL SIGNALS
    // =====================================

    wire raw_reg_write;
    wire raw_mem_read;
    wire raw_mem_write;
    wire raw_alu_src;
    wire raw_branch;
    wire raw_jump;

    wire [31:0] rf_read_data1;
    wire [31:0] rf_read_data2;

    // =====================================
    // 1. INSTRUCTION DECODER
    // =====================================

    instruction_decoder DECODER (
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

    // =====================================
    // 2. CONTROL UNIT
    // =====================================

    cpu_control_decode CONTROL (
        .instruction(instruction),

        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),

        .reg_write(raw_reg_write),
        .mem_read(raw_mem_read),
        .mem_write(raw_mem_write),
        .alu_src(raw_alu_src),

        .alu_control(alu_control),
        .imm_select(imm_select),

        .branch(raw_branch),
        .jump(raw_jump),
        .branch_ne(branch_ne),

        .result_src(result_src),
        .illegal_instr(illegal_instr),

        .immediate(immediate)
    );

    // =====================================
    // 3. REGISTER FILE
    // =====================================

    register_file RF (
        .clk(clk),
        .reset(reset),

        .read_reg1(rs1),
        .read_data1(rf_read_data1),

        .read_reg2(rs2),
        .read_data2(rf_read_data2),

        .write_reg(wb_write_reg),
        .write_data(wb_write_data),
        .reg_write(wb_reg_write)
    );

    // =====================================
    // 4. WB-TO-ID BYPASS
    // =====================================

    // If WB writes the same register
    // that ID is reading, use WB data
    // directly instead of the RF output.

    assign read_data1 =
        (wb_reg_write &&
         (wb_write_reg != 5'd0) &&
         (wb_write_reg == rs1))
        ? wb_write_data
        : rf_read_data1;

    assign read_data2 =
        (wb_reg_write &&
         (wb_write_reg != 5'd0) &&
         (wb_write_reg == rs2))
        ? wb_write_data
        : rf_read_data2;

    // =====================================
    // 5. ILLEGAL INSTRUCTION PROTECTION
    // =====================================

    assign reg_write = raw_reg_write && !illegal_instr;
    assign mem_read  = raw_mem_read  && !illegal_instr;
    assign mem_write = raw_mem_write && !illegal_instr;

    assign alu_src = raw_alu_src && !illegal_instr;
    assign branch  = raw_branch  && !illegal_instr;
    assign jump    = raw_jump    && !illegal_instr;

endmodule