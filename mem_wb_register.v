module mem_wb_register (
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

    output reg [31:0] pc_plus4_out,
    output reg [31:0] alu_result_out,
    output reg [31:0] memory_read_data_out,
    output reg [31:0] immediate_out,
    output reg [4:0] rd_out,

    output reg reg_write_out,
    output reg [1:0] result_src_out
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc_plus4_out          <= 32'b0;
            alu_result_out        <= 32'b0;
            memory_read_data_out  <= 32'b0;
            immediate_out         <= 32'b0;
            rd_out                <= 5'b0;
            reg_write_out         <= 1'b0;
            result_src_out        <= 2'b0;
        end
        else if (flush) begin
            pc_plus4_out          <= 32'b0;
            alu_result_out        <= 32'b0;
            memory_read_data_out  <= 32'b0;
            immediate_out         <= 32'b0;
            rd_out                <= 5'b0;
            reg_write_out         <= 1'b0;
            result_src_out        <= 2'b0;
        end
        else if (!stall) begin
            pc_plus4_out          <= pc_plus4_in;
            alu_result_out        <= alu_result_in;
            memory_read_data_out  <= memory_read_data_in;
            immediate_out         <= immediate_in;
            rd_out                <= rd_in;
            reg_write_out         <= reg_write_in;
            result_src_out        <= result_src_in;
        end
    end

endmodule