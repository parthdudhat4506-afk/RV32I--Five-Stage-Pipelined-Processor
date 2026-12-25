module cpu_control_decode (

    // Instruction fields from decoder
    input wire [31:0] instruction,
    input wire [6:0] opcode,
    input wire [2:0] funct3,
    input wire [6:0] funct7,

    // Control signals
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
    output wire illegal_instr,

    // Immediate output
    output wire [31:0] immediate
);

    // Control Unit
    control_unit CU (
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

    // Immediate Generator
    immediate_generator IMM_GEN (
        .instruction(instruction),
        .imm_select(imm_select),
        .immediate(immediate)
    );

endmodule