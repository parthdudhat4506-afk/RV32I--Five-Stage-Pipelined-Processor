module writeback_mux (

    input wire [31:0] alu_result,
    input wire [31:0] memory_read_data,
    input wire [31:0] pc_plus4,
    input wire [31:0] immediate,

    input wire [1:0] result_src,

    output reg [31:0] writeback_data

);

    always @(*) begin

        case (result_src)

            2'b00: begin
                writeback_data = alu_result;
            end

            2'b01: begin
                writeback_data = memory_read_data;
            end

            2'b10: begin
                writeback_data = pc_plus4;
            end

            2'b11: begin
                writeback_data = immediate;
            end

            default: begin
                writeback_data = 32'b0;
            end

        endcase

    end

endmodule