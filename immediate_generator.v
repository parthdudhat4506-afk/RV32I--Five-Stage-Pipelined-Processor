module immediate_generator (
    input  wire [31:0] instruction,
    input  wire [2:0]  imm_select,

    output reg  [31:0] immediate
);

    // Immediate format selection
    // 000 = I-Type
    // 001 = S-Type
    // 010 = B-Type
    // 011 = U-Type
    // 100 = J-Type

    always @(*) begin

        // Default output
        immediate = 32'b0;

        case (imm_select)

            // I-Type Immediate
            3'b000: begin
                immediate = {
                    {20{instruction[31]}},
                    instruction[31:20]
                };
            end

            // S-Type Immediate
            3'b001: begin
                immediate = {
                    {20{instruction[31]}},
                    instruction[31:25],
                    instruction[11:7]
                };
            end

            // B-Type Immediate
            3'b010: begin
                immediate = {
                    {19{instruction[31]}},
                    instruction[31],
                    instruction[7],
                    instruction[30:25],
                    instruction[11:8],
                    1'b0
                };
            end

            // U-Type Immediate
            3'b011: begin
                immediate = {
                    instruction[31:12],
                    12'b0
                };
            end

            // J-Type Immediate
            3'b100: begin
                immediate = {
                    {11{instruction[31]}},
                    instruction[31],
                    instruction[19:12],
                    instruction[20],
                    instruction[30:21],
                    1'b0
                };
            end

            // Invalid selection
            default: begin
                immediate = 32'b0;
            end

        endcase

    end

endmodule