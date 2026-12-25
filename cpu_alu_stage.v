module cpu_alu_stage (

    input wire [31:0] read_data1,
    input wire [31:0] read_data2,

    input wire [31:0] immediate,

    input wire alu_src,
    input wire [4:0] alu_control,

    input wire carry_in,

    output wire [31:0] alu_result,

    output wire zero,
    output wire negative,
    output wire carry,
    output wire overflow

);

    // Select ALU second operand
    wire [31:0] alu_operand_b;

    assign alu_operand_b =
        (alu_src) ? immediate : read_data2;

    // ALU integration
    alu ALU_UNIT (

        .A(read_data1),
        .B(alu_operand_b),

        .ALU_Control(alu_control),
        .CarryIn(carry_in),

        .Result(alu_result),

        .Zero(zero),
        .Negative(negative),
        .Carry(carry),
        .Overflow(overflow)

    );

endmodule