module pipeline_mem_wb_stage (
    input wire clk,
    input wire reset,
    input wire stall,
    input wire flush,

    input wire [31:0] pc_plus4_in,
    input wire [31:0] alu_result_in,
    input wire [31:0] memory_read_data_in,
    input wire [31:0] immediate_in,

    input wire [4:0] rd_in,
    input wire reg_write_in,
    input wire [1:0] result_src_in,

    output wire [31:0] pc_plus4_out,
    output wire [31:0] alu_result_out,
    output wire [31:0] memory_read_data_out,
    output wire [31:0] immediate_out,

    output wire [4:0] rd_out,
    output wire reg_write_out,
    output wire [1:0] result_src_out
);

    mem_wb_register MEM_WB (
        .clk(clk),
        .reset(reset),
        .stall(stall),
        .flush(flush),

        .pc_plus4_in(pc_plus4_in),
        .alu_result_in(alu_result_in),
        .memory_read_data_in(memory_read_data_in),
        .immediate_in(immediate_in),

        .rd_in(rd_in),
        .reg_write_in(reg_write_in),
        .result_src_in(result_src_in),

        .pc_plus4_out(pc_plus4_out),
        .alu_result_out(alu_result_out),
        .memory_read_data_out(memory_read_data_out),
        .immediate_out(immediate_out),

        .rd_out(rd_out),
        .reg_write_out(reg_write_out),
        .result_src_out(result_src_out)
    );

endmodule