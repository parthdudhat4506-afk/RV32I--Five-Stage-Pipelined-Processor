module instruction_decoder (

    input wire [31:0] instruction,

    // Instruction fields
    output wire [6:0] opcode,
    output wire [4:0] rd,
    output wire [2:0] funct3,
    output wire [4:0] rs1,
    output wire [4:0] rs2,
    output wire [6:0] funct7,

    // Instruction type identification
    output wire is_R_type,
    output wire is_I_type,
    output wire is_S_type,
    output wire is_B_type,
    output wire is_U_type,
    output wire is_J_type

);

    // Extract instruction fields

    assign opcode = instruction[6:0];

    assign rd = instruction[11:7];

    assign funct3 = instruction[14:12];

    assign rs1 = instruction[19:15];

    assign rs2 = instruction[24:20];

    assign funct7 = instruction[31:25];


    // R-Type: Register-register operations
    assign is_R_type = (opcode == 7'b0110011);


    // I-Type: Immediate and load operations
    assign is_I_type =
        (opcode == 7'b0010011) ||
        (opcode == 7'b0000011) ||
        (opcode == 7'b1100111);


    // S-Type: Store operations
    assign is_S_type = (opcode == 7'b0100011);


    // B-Type: Branch operations
    assign is_B_type = (opcode == 7'b1100011);


    // U-Type: Upper immediate operations
    assign is_U_type =
        (opcode == 7'b0110111) ||
        (opcode == 7'b0010111);


    // J-Type: Jump operation
    assign is_J_type = (opcode == 7'b1101111);


endmodule