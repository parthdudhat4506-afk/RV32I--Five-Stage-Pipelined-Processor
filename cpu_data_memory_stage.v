module cpu_data_memory_stage (

    input wire clk,
    input wire reset,

    input wire mem_read,
    input wire mem_write,

    input wire [31:0] alu_result,
    input wire [31:0] read_data2,

    output wire [31:0] memory_read_data

);

    data_memory DMEM (

        .clk(clk),
        .reset(reset),

        .mem_read(mem_read),
        .mem_write(mem_write),

        .address(alu_result),
        .write_data(read_data2),

        .read_data(memory_read_data)

    );

endmodule