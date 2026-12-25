module cpu_frontend (
    input wire clk,
    input wire reset,

    // PC control
    input wire pc_write,
    input wire [31:0] next_pc,

    // Register File write-back interface
    input wire reg_write,
    input wire [4:0] write_reg,
    input wire [31:0] write_data,

    // Program Counter output
    output wire [31:0] pc,
    output wire [31:0] pc_plus4,

    // Instruction output
    output wire [31:0] instruction,

    // Decoded instruction fields
    output wire [6:0] opcode,
    output wire [4:0] rd,
    output wire [2:0] funct3,
    output wire [4:0] rs1,
    output wire [4:0] rs2,
    output wire [6:0] funct7,

    // Instruction type outputs
    output wire is_R_type,
    output wire is_I_type,
    output wire is_S_type,
    output wire is_B_type,
    output wire is_U_type,
    output wire is_J_type,

    // Register File read data
    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);

    // 1. Program Counter
    program_counter PC (
        .clk(clk),
        .reset(reset),
        .pc_write(pc_write),
        .next_pc(next_pc),
        .pc(pc)
    );

    // Sequential next address
    assign pc_plus4 = pc + 32'd4;

    // 2. Instruction Memory
    instruction_memory IMEM (
        .address(pc),
        .instruction(instruction)
    );

    // 3. Instruction Decoder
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

    // 4. Register File
    register_file RF (
        .clk(clk),
        .reset(reset),
        .read_reg1(rs1),
        .read_data1(read_data1),
        .read_reg2(rs2),
        .read_data2(read_data2),
        .write_reg(write_reg),
        .write_data(write_data),
        .reg_write(reg_write)
    );

endmodule