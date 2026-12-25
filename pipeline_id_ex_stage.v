module pipeline_id_ex_stage (

    input wire clk,
    input wire reset,
    input wire stall,
    input wire flush,

    // ID Stage inputs
    input wire [31:0] pc_in,
    input wire [31:0] pc_plus4_in,

    input wire [31:0] read_data1_in,
    input wire [31:0] read_data2_in,
    input wire [31:0] immediate_in,

    input wire [4:0] rs1_in,
    input wire [4:0] rs2_in,
    input wire [4:0] rd_in,

    input wire [2:0] funct3_in,
    input wire [6:0] funct7_in,

    // Control signals
    input wire reg_write_in,
    input wire mem_read_in,
    input wire mem_write_in,
    input wire alu_src_in,
    input wire alu_a_src_in,
    input wire [4:0] alu_control_in,
    input wire branch_in,
    input wire jump_in,
    input wire [1:0] result_src_in,

    // EX Stage outputs
    output wire [31:0] pc_out,
    output wire [31:0] pc_plus4_out,

    output wire [31:0] read_data1_out,
    output wire [31:0] read_data2_out,
    output wire [31:0] immediate_out,

    output wire [4:0] rs1_out,
    output wire [4:0] rs2_out,
    output wire [4:0] rd_out,

    output wire [2:0] funct3_out,
    output wire [6:0] funct7_out,

    output wire reg_write_out,
    output wire mem_read_out,
    output wire mem_write_out,
    output wire alu_src_out,
    output wire alu_a_src_out,
    output wire [4:0] alu_control_out,
    output wire branch_out,
    output wire jump_out,
    output wire [1:0] result_src_out
);

    id_ex_register ID_EX (
        .clk(clk),
        .reset(reset),
        .stall(stall),
        .flush(flush),

        .pc_in(pc_in),
        .pc_plus4_in(pc_plus4_in),

        .read_data1_in(read_data1_in),
        .read_data2_in(read_data2_in),
        .immediate_in(immediate_in),

        .rs1_in(rs1_in),
        .rs2_in(rs2_in),
        .rd_in(rd_in),

        .funct3_in(funct3_in),
        .funct7_in(funct7_in),

        .reg_write_in(reg_write_in),
        .mem_read_in(mem_read_in),
        .mem_write_in(mem_write_in),
        .alu_src_in(alu_src_in),
        .alu_a_src_in(alu_a_src_in),
        .alu_control_in(alu_control_in),

        .branch_in(branch_in),
        .jump_in(jump_in),
        .result_src_in(result_src_in),

        .pc_out(pc_out),
        .pc_plus4_out(pc_plus4_out),

        .read_data1_out(read_data1_out),
        .read_data2_out(read_data2_out),
        .immediate_out(immediate_out),

        .rs1_out(rs1_out),
        .rs2_out(rs2_out),
        .rd_out(rd_out),

        .funct3_out(funct3_out),
        .funct7_out(funct7_out),

        .reg_write_out(reg_write_out),
        .mem_read_out(mem_read_out),
        .mem_write_out(mem_write_out),
        .alu_src_out(alu_src_out),
        .alu_a_src_out(alu_a_src_out),
        .alu_control_out(alu_control_out),

        .branch_out(branch_out),
        .jump_out(jump_out),
        .result_src_out(result_src_out)
    );

endmodule