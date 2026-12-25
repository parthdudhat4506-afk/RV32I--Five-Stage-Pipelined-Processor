module execute_stage (
    input wire [31:0] pc_in,
    input wire [31:0] pc_plus4_in,
    input wire [31:0] read_data1_in,
    input wire [31:0] read_data2_in,
    input wire [31:0] immediate_in,

    input wire [4:0] rs1_in,
    input wire [4:0] rs2_in,
    input wire [4:0] rd_in,

    input wire reg_write_in,
    input wire mem_read_in,
    input wire mem_write_in,
    input wire alu_src_in,
    input wire alu_a_src_in,
    input wire [4:0] alu_control_in,
    input wire [1:0] result_src_in,

    input wire ex_mem_reg_write,
    input wire ex_mem_mem_read,
    input wire [4:0] ex_mem_rd,
    input wire [31:0] ex_mem_alu_result,

    input wire mem_wb_reg_write,
    input wire [4:0] mem_wb_rd,
    input wire [31:0] mem_wb_writeback_data,

    output wire [31:0] pc_plus4_out,
    output wire [31:0] alu_result_out,
    output wire [31:0] store_data_out,
    output wire [31:0] immediate_out,
    output wire [4:0] rd_out,

    output wire reg_write_out,
    output wire mem_read_out,
    output wire mem_write_out,
    output wire [1:0] result_src_out,

    output wire [1:0] forward_a_out,
    output wire [1:0] forward_b_out,

    // NEW: Forwarded register values for branch comparison
    output wire [31:0] forwarded_a_out,
    output wire [31:0] forwarded_b_out
);

    wire [31:0] alu_a;
    wire [31:0] alu_b;

    wire alu_zero;
    wire alu_negative;
    wire alu_carry;
    wire alu_overflow;

    forwarding_unit FORWARDING (
        .id_ex_rs1(rs1_in),
        .id_ex_rs2(rs2_in),

        .ex_mem_reg_write(ex_mem_reg_write && !ex_mem_mem_read),
        .ex_mem_rd(ex_mem_rd),

        .mem_wb_reg_write(mem_wb_reg_write),
        .mem_wb_rd(mem_wb_rd),

        .forward_a(forward_a_out),
        .forward_b(forward_b_out)
    );

    assign forwarded_a_out =
        (forward_a_out == 2'b10) ? ex_mem_alu_result :
        (forward_a_out == 2'b01) ? mem_wb_writeback_data :
                                   read_data1_in;

    assign forwarded_b_out =
        (forward_b_out == 2'b10) ? ex_mem_alu_result :
        (forward_b_out == 2'b01) ? mem_wb_writeback_data :
                                   read_data2_in;

    // AUIPC uses PC; other instructions use forwarded rs1
    assign alu_a = alu_a_src_in ? pc_in : forwarded_a_out;

    // Select immediate or forwarded rs2
    assign alu_b = alu_src_in ? immediate_in : forwarded_b_out;

    alu ALU_UNIT (
        .A(alu_a),
        .B(alu_b),
        .ALU_Control(alu_control_in),
        .CarryIn(1'b0),

        .Result(alu_result_out),
        .Zero(alu_zero),
        .Negative(alu_negative),
        .Carry(alu_carry),
        .Overflow(alu_overflow)
    );

    // Store data uses forwarded rs2
    assign store_data_out = forwarded_b_out;

    assign pc_plus4_out = pc_plus4_in;
    assign immediate_out = immediate_in;
    assign rd_out = rd_in;

    assign reg_write_out = reg_write_in;
    assign mem_read_out = mem_read_in;
    assign mem_write_out = mem_write_in;
    assign result_src_out = result_src_in;

endmodule