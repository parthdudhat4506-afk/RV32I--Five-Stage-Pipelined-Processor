module alu_operand_a_mux (
    input wire [31:0] read_data1,
    input wire [31:0] pc,
    input wire alu_a_src,
    output wire [31:0] alu_operand_a
);

assign alu_operand_a = alu_a_src ? pc : read_data1;

endmodule