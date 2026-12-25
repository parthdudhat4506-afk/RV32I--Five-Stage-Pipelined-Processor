module pipelined_cpu (
    input wire clk,
    input wire reset,

    output wire [31:0] current_pc,
    output wire [31:0] writeback_data,
    output wire [4:0] writeback_rd,
    output wire writeback_enable
);

    // =====================================
    // HAZARD CONTROL SIGNALS
    // =====================================

    wire hazard_pc_write;
    wire hazard_if_id_write;
    wire hazard_id_ex_flush;
    wire hazard_detected;

    wire if_id_uses_rs1;
    wire if_id_uses_rs2;

    // =====================================
    // CONTROL FLOW SIGNALS
    // =====================================

    wire branch_taken;
    wire branch_redirect;
    wire jump_redirect;
    wire control_flush;

    wire pc_write_final;
    wire [1:0] pc_select;
    wire [31:0] selected_next_pc;

    wire [31:0] branch_target;
    wire [31:0] jump_target;
    wire [31:0] jalr_target;
    wire [31:0] jalr_sum;

    // =====================================
    // IF STAGE - FETCH
    // =====================================

    wire [31:0] if_pc;
    wire [31:0] if_pc4;
    wire [31:0] if_instruction;

    pipeline_fetch_stage FETCH (
        .clk(clk),
        .reset(reset),

        .pc_write(pc_write_final),
        .next_pc(selected_next_pc),

        .if_id_stall(!hazard_if_id_write),
        .if_id_flush(control_flush),

        .fetch_pc(if_pc),
        .if_id_pc(current_pc),
        .if_id_pc_plus4(if_pc4),
        .if_id_instruction(if_instruction)
    );

    // =====================================
    // ID STAGE - DECODE
    // =====================================

    wire [6:0] id_opcode;
    wire [4:0] id_rd;
    wire [4:0] id_rs1;
    wire [4:0] id_rs2;

    wire [2:0] id_funct3;
    wire [6:0] id_funct7;

    wire id_is_R;
    wire id_is_I;
    wire id_is_S;
    wire id_is_B;
    wire id_is_U;
    wire id_is_J;

    wire [31:0] id_read1;
    wire [31:0] id_read2;
    wire [31:0] id_immediate;

    wire id_reg_write;
    wire id_mem_read;
    wire id_mem_write;
    wire id_alu_src;
    wire id_branch;
    wire id_jump;

    wire [4:0] id_alu_control;
    wire [1:0] id_result_src;

    wire [2:0] id_imm_select;
    wire id_branch_ne;
    wire id_illegal;

    pipeline_decode_stage DECODE (
        .clk(clk),
        .reset(reset),

        .instruction(if_instruction),

        .wb_reg_write(writeback_enable),
        .wb_write_reg(writeback_rd),
        .wb_write_data(writeback_data),

        .opcode(id_opcode),
        .rd(id_rd),
        .funct3(id_funct3),
        .rs1(id_rs1),
        .rs2(id_rs2),
        .funct7(id_funct7),

        .is_R_type(id_is_R),
        .is_I_type(id_is_I),
        .is_S_type(id_is_S),
        .is_B_type(id_is_B),
        .is_U_type(id_is_U),
        .is_J_type(id_is_J),

        .read_data1(id_read1),
        .read_data2(id_read2),

        .reg_write(id_reg_write),
        .mem_read(id_mem_read),
        .mem_write(id_mem_write),
        .alu_src(id_alu_src),
        .alu_control(id_alu_control),

        .imm_select(id_imm_select),
        .branch(id_branch),
        .jump(id_jump),
        .branch_ne(id_branch_ne),
        .result_src(id_result_src),

        .immediate(id_immediate),
        .illegal_instr(id_illegal)
    );

    // =====================================
    // SOURCE REGISTER USAGE
    // =====================================

    // rs1 is used by:
    // R-type, I-type ALU, LOAD, STORE,
    // BRANCH and JALR.

    assign if_id_uses_rs1 =
        (id_opcode == 7'b0110011) ||
        (id_opcode == 7'b0010011) ||
        (id_opcode == 7'b0000011) ||
        (id_opcode == 7'b0100011) ||
        (id_opcode == 7'b1100011) ||
        (id_opcode == 7'b1100111);

    // rs2 is used by:
    // R-type, STORE and BRANCH.

    assign if_id_uses_rs2 =
        (id_opcode == 7'b0110011) ||
        (id_opcode == 7'b0100011) ||
        (id_opcode == 7'b1100011);

    // =====================================
    // HAZARD DETECTION UNIT
    // =====================================

    hazard_detection_unit HAZARD_UNIT (

        .id_ex_mem_read(ex_mem_read),
        .id_ex_rd(ex_rd),

        .if_id_rs1(id_rs1),
        .if_id_rs2(id_rs2),

        .if_id_uses_rs1(if_id_uses_rs1),
        .if_id_uses_rs2(if_id_uses_rs2),

        .pc_write(hazard_pc_write),
        .if_id_write(hazard_if_id_write),
        .id_ex_flush(hazard_id_ex_flush),
        .hazard_detected(hazard_detected)
    );

    // =====================================
    // AUIPC CONTROL
    // =====================================

    wire id_alu_a_src;

    assign id_alu_a_src =
        (id_opcode == 7'b0010111);

    // =====================================
    // ID / EX PIPELINE REGISTER
    // =====================================

    wire [31:0] ex_pc;
    wire [31:0] ex_pc4;
    wire [31:0] ex_read1;
    wire [31:0] ex_read2;
    wire [31:0] ex_imm;

    wire [4:0] ex_rs1;
    wire [4:0] ex_rs2;
    wire [4:0] ex_rd;

    wire [2:0] ex_funct3;
    wire [6:0] ex_funct7;

    wire ex_reg_write;
    wire ex_mem_read;
    wire ex_mem_write;

    wire ex_alu_src;
    wire ex_alu_a_src;

    wire [4:0] ex_alu_control;

    wire ex_branch;
    wire ex_jump;

    wire [1:0] ex_result_src;

    pipeline_id_ex_stage ID_EX (

        .clk(clk),
        .reset(reset),

        .stall(1'b0),
        .flush(hazard_id_ex_flush || control_flush),

        .pc_in(current_pc),
        .pc_plus4_in(if_pc4),

        .read_data1_in(id_read1),
        .read_data2_in(id_read2),
        .immediate_in(id_immediate),

        .rs1_in(id_rs1),
        .rs2_in(id_rs2),
        .rd_in(id_rd),

        .funct3_in(id_funct3),
        .funct7_in(id_funct7),

        .reg_write_in(id_reg_write),
        .mem_read_in(id_mem_read),
        .mem_write_in(id_mem_write),

        .alu_src_in(id_alu_src),
        .alu_a_src_in(id_alu_a_src),
        .alu_control_in(id_alu_control),

        .branch_in(id_branch),
        .jump_in(id_jump),
        .result_src_in(id_result_src),

        .pc_out(ex_pc),
        .pc_plus4_out(ex_pc4),

        .read_data1_out(ex_read1),
        .read_data2_out(ex_read2),
        .immediate_out(ex_imm),

        .rs1_out(ex_rs1),
        .rs2_out(ex_rs2),
        .rd_out(ex_rd),

        .funct3_out(ex_funct3),
        .funct7_out(ex_funct7),

        .reg_write_out(ex_reg_write),
        .mem_read_out(ex_mem_read),
        .mem_write_out(ex_mem_write),

        .alu_src_out(ex_alu_src),
        .alu_a_src_out(ex_alu_a_src),
        .alu_control_out(ex_alu_control),

        .branch_out(ex_branch),
        .jump_out(ex_jump),
        .result_src_out(ex_result_src)
    );

    // =====================================
    // EX STAGE - EXECUTE
    // =====================================

    wire [31:0] ex_out_pc4;
    wire [31:0] ex_alu_result;
    wire [31:0] ex_store_data;
    wire [31:0] ex_out_imm;

    wire [31:0] ex_forwarded_a;
    wire [31:0] ex_forwarded_b;

    wire [4:0] ex_out_rd;

    wire ex_out_reg_write;
    wire ex_out_mem_read;
    wire ex_out_mem_write;

    wire [1:0] ex_out_result_src;

    wire [1:0] forward_a;
    wire [1:0] forward_b;

    // EX/MEM forwarding signals

    wire [31:0] mem_alu_result;
    wire [4:0] mem_rd;

    wire mem_reg_write;
    wire mem_mem_read;

    // MEM/WB signals

    wire [31:0] wb_pc4;
    wire [31:0] wb_alu;
    wire [31:0] wb_mem;
    wire [31:0] wb_imm;

    wire [1:0] wb_result_src;

    execute_stage EXECUTE (

        .pc_in(ex_pc),
        .pc_plus4_in(ex_pc4),

        .read_data1_in(ex_read1),
        .read_data2_in(ex_read2),
        .immediate_in(ex_imm),

        .rs1_in(ex_rs1),
        .rs2_in(ex_rs2),
        .rd_in(ex_rd),

        .reg_write_in(ex_reg_write),
        .mem_read_in(ex_mem_read),
        .mem_write_in(ex_mem_write),

        .alu_src_in(ex_alu_src),
        .alu_a_src_in(ex_alu_a_src),
        .alu_control_in(ex_alu_control),
        .result_src_in(ex_result_src),

        .ex_mem_reg_write(mem_reg_write),
        .ex_mem_mem_read(mem_mem_read),
        .ex_mem_rd(mem_rd),
        .ex_mem_alu_result(mem_alu_result),

        .mem_wb_reg_write(writeback_enable),
        .mem_wb_rd(writeback_rd),
        .mem_wb_writeback_data(writeback_data),

        .pc_plus4_out(ex_out_pc4),
        .alu_result_out(ex_alu_result),
        .store_data_out(ex_store_data),
        .immediate_out(ex_out_imm),
        .rd_out(ex_out_rd),

        .reg_write_out(ex_out_reg_write),
        .mem_read_out(ex_out_mem_read),
        .mem_write_out(ex_out_mem_write),
        .result_src_out(ex_out_result_src),

        .forward_a_out(forward_a),
        .forward_b_out(forward_b),

        .forwarded_a_out(ex_forwarded_a),
        .forwarded_b_out(ex_forwarded_b)
    );

    // =====================================
    // BRANCH DECISION
    // =====================================

    branch_unit BRANCH_CHECK (
        .data_a(ex_forwarded_a),
        .data_b(ex_forwarded_b),
        .funct3(ex_funct3),
        .branch(ex_branch),
        .branch_taken(branch_taken)
    );

    // =====================================
    // BRANCH TARGET
    // =====================================

    branch_target_generator BRANCH_TARGET (
        .pc(ex_pc),
        .immediate(ex_imm),
        .branch_target(branch_target)
    );

    // =====================================
    // JAL TARGET
    // =====================================

    assign jump_target = ex_pc + ex_imm;

    // =====================================
    // JALR TARGET
    // =====================================

    assign jalr_sum = ex_forwarded_a + ex_imm;

    // Clear bit 0 as required by RISC-V JALR.

    assign jalr_target = {jalr_sum[31:1], 1'b0};

    // =====================================
    // CONTROL FLOW REDIRECTION
    // =====================================

    assign branch_redirect = ex_branch && branch_taken;

    assign jump_redirect = ex_jump;

    // Flush younger instructions after
    // taken branch, JAL or JALR.

    assign control_flush =
        branch_redirect || jump_redirect;

    // Control-flow redirect has priority
    // over load-use hazard stall.

    assign pc_write_final =
        control_flush ? 1'b1 : hazard_pc_write;

    // =====================================
    // PC SELECTOR
    //
    // 00 = PC + 4
    // 01 = Branch target
    // 10 = JAL target
    // 11 = JALR target
    // =====================================

    assign pc_select =
        ex_jump
            ? (ex_alu_src ? 2'b11 : 2'b10)
            : (branch_redirect ? 2'b01 : 2'b00);

    pc_next_selector PC_SELECTOR (
        .pc_plus4(if_pc + 32'd4),
        .branch_target(branch_target),
        .jump_target(jump_target),
        .jalr_target(jalr_target),
        .pc_select(pc_select),
        .next_pc(selected_next_pc)
    );

    // =====================================
    // EX / MEM PIPELINE REGISTER
    // =====================================

    wire [31:0] mem_pc4;
    wire [31:0] mem_store;
    wire [31:0] mem_imm;

    wire mem_write_enable;

    wire [1:0] mem_result_src;

    pipeline_ex_mem_stage EX_MEM (

        .clk(clk),
        .reset(reset),

        .stall(1'b0),
        .flush(1'b0),

        .pc_plus4_in(ex_out_pc4),
        .alu_result_in(ex_alu_result),
        .store_data_in(ex_store_data),
        .immediate_in(ex_out_imm),

        .rd_in(ex_out_rd),

        .reg_write_in(ex_out_reg_write),
        .mem_read_in(ex_out_mem_read),
        .mem_write_in(ex_out_mem_write),
        .result_src_in(ex_out_result_src),

        .pc_plus4_out(mem_pc4),
        .alu_result_out(mem_alu_result),
        .store_data_out(mem_store),
        .immediate_out(mem_imm),

        .rd_out(mem_rd),

        .reg_write_out(mem_reg_write),
        .mem_read_out(mem_mem_read),
        .mem_write_out(mem_write_enable),
        .result_src_out(mem_result_src)
    );

    // =====================================
    // MEM STAGE - MEMORY ACCESS
    // =====================================

    wire [31:0] mem_read_data;

    pipeline_mem_stage MEMORY (

        .clk(clk),
        .reset(reset),

        .alu_result_in(mem_alu_result),
        .store_data_in(mem_store),

        .mem_read_in(mem_mem_read),
        .mem_write_in(mem_write_enable),

        .memory_read_data_out(mem_read_data)
    );

    // =====================================
    // MEM / WB PIPELINE REGISTER
    // =====================================

    pipeline_mem_wb_stage MEM_WB (

        .clk(clk),
        .reset(reset),

        .stall(1'b0),
        .flush(1'b0),

        .pc_plus4_in(mem_pc4),
        .alu_result_in(mem_alu_result),
        .memory_read_data_in(mem_read_data),
        .immediate_in(mem_imm),

        .rd_in(mem_rd),
        .reg_write_in(mem_reg_write),
        .result_src_in(mem_result_src),

        .pc_plus4_out(wb_pc4),
        .alu_result_out(wb_alu),
        .memory_read_data_out(wb_mem),
        .immediate_out(wb_imm),

        .rd_out(writeback_rd),
        .reg_write_out(writeback_enable),
        .result_src_out(wb_result_src)
    );

    // =====================================
    // WB STAGE - WRITEBACK
    // =====================================

    writeback_mux WRITEBACK (

        .alu_result(wb_alu),
        .memory_read_data(wb_mem),
        .pc_plus4(wb_pc4),
        .immediate(wb_imm),

        .result_src(wb_result_src),
        .writeback_data(writeback_data)
    );

endmodule