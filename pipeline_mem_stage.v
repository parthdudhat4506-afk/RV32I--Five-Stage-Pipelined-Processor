module pipeline_mem_stage (
    input wire clk,
    input wire reset,

    input wire [31:0] alu_result_in,
    input wire [31:0] store_data_in,

    input wire mem_read_in,
    input wire mem_write_in,

    output wire [31:0] memory_read_data_out
);

    cpu_data_memory_stage MEM (
        .clk(clk),
        .reset(reset),

        .mem_read(mem_read_in),
        .mem_write(mem_write_in),

        .alu_result(alu_result_in),
        .read_data2(store_data_in),

        .memory_read_data(memory_read_data_out)
    );

endmodule