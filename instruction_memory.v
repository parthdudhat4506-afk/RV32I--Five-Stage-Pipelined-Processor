module instruction_memory (
    input wire [31:0] address,
    output wire [31:0] instruction
);

    // 256 words, each 32 bits
    reg [31:0] memory [0:255];

    // Read instruction using word address
    assign instruction = memory[address[9:2]];

    // Initialize instruction memory
    integer i;

    initial begin

        // Initialize memory with NOP instructions
        for (i = 0; i < 256; i = i + 1) begin
            memory[i] = 32'h00000013;
        end

        // Sample RISC-V instructions
        memory[0] = 32'h002081B3; // ADD x3, x1, x2
        memory[1] = 32'h40208233; // SUB x4, x1, x2
        memory[2] = 32'h0020F2B3; // AND x5, x1, x2
        memory[3] = 32'h0020E333; // OR  x6, x1, x2
        memory[4] = 32'h0020C3B3; // XOR x7, x1, x2
        memory[5] = 32'h0040A403; // LW x8, 4(x1)
        memory[6] = 32'h0080A423; // SW x8, 8(x1)
        memory[7] = 32'h00208463; // BEQ x1, x2, 8
        memory[8] = 32'h008000EF; // JAL x1, 8

    end

endmodule