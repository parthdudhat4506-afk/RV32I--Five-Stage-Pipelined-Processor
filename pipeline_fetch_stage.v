module pipeline_fetch_stage (
    input wire clk,
    input wire reset,

    // PC control
    input wire pc_write,
    input wire [31:0] next_pc,

    // IF/ID control
    input wire if_id_stall,
    input wire if_id_flush,

    // Fetch stage outputs
    output wire [31:0] fetch_pc,

    // IF/ID pipeline register outputs
    output wire [31:0] if_id_pc,
    output wire [31:0] if_id_pc_plus4,
    output wire [31:0] if_id_instruction
);

    // Internal signals
    wire [31:0] fetched_instruction;
    wire [31:0] fetch_pc_plus4;

    // 1. Program Counter
    program_counter PC (
        .clk(clk),
        .reset(reset),
        .pc_write(pc_write),
        .next_pc(next_pc),
        .pc(fetch_pc)
    );

    // 2. Calculate PC + 4
    assign fetch_pc_plus4 = fetch_pc + 32'd4;

    // 3. Instruction Memory
    instruction_memory IMEM (
        .address(fetch_pc),
        .instruction(fetched_instruction)
    );

    // 4. IF/ID Pipeline Register
    if_id_register IF_ID (
        .clk(clk),
        .reset(reset),
        .stall(if_id_stall),
        .flush(if_id_flush),

        .pc_in(fetch_pc),
        .pc_plus4_in(fetch_pc_plus4),
        .instruction_in(fetched_instruction),

        .pc_out(if_id_pc),
        .pc_plus4_out(if_id_pc_plus4),
        .instruction_out(if_id_instruction)
    );

endmodule