module alu (
    input  [31:0] A,
    input  [31:0] B,
    input  [4:0]  ALU_Control,
    input         CarryIn,

    output reg [31:0] Result,

    output Zero,
    output Negative,
    output reg Carry,
    output reg Overflow
);

reg [32:0] temp;
reg [4:0] shift_amount;

always @(*) begin

    Result = 32'b0;
    temp = 33'b0;
    Carry = 1'b0;
    Overflow = 1'b0;

    shift_amount = B[4:0];

    case (ALU_Control)

        // 1. ADD
        5'b00000: begin
            temp = {1'b0, A} + {1'b0, B};
            Result = temp[31:0];
            Carry = temp[32];

            Overflow =
                (~(A[31] ^ B[31])) &
                (Result[31] ^ A[31]);
        end

        // 2. SUB
        5'b00001: begin
            temp = {1'b0, A} - {1'b0, B};
            Result = temp[31:0];
            Carry = ~temp[32];

            Overflow =
                (A[31] ^ B[31]) &
                (Result[31] ^ A[31]);
        end

        // 3. ADD WITH CARRY
        5'b00010: begin
            temp = {1'b0, A} + {1'b0, B} + CarryIn;
            Result = temp[31:0];
            Carry = temp[32];

            Overflow =
                (~(A[31] ^ B[31])) &
                (Result[31] ^ A[31]);
        end

        // 4. SUB WITH BORROW
        5'b00011: begin
            temp = {1'b0, A} - {1'b0, B} - CarryIn;
            Result = temp[31:0];
            Carry = ~temp[32];

            Overflow =
                (A[31] ^ B[31]) &
                (Result[31] ^ A[31]);
        end

        // 5. AND
        5'b00100: Result = A & B;

        // 6. OR
        5'b00101: Result = A | B;

        // 7. XOR
        5'b00110: Result = A ^ B;

        // 8. NOT
        5'b00111: Result = ~A;

        // 9. NAND
        5'b01000: Result = ~(A & B);

        // 10. NOR
        5'b01001: Result = ~(A | B);

        // 11. XNOR
        5'b01010: Result = ~(A ^ B);

        // 12. SHIFT LEFT LOGICAL
        5'b01011: Result = A << shift_amount;

        // 13. SHIFT RIGHT LOGICAL
        5'b01100: Result = A >> shift_amount;

        // 14. SHIFT RIGHT ARITHMETIC
        5'b01101: Result = $signed(A) >>> shift_amount;

        // 15. ROTATE LEFT
        5'b01110: begin
            Result =
                (A << shift_amount) |
                (A >> (32 - shift_amount));
        end

        // 16. ROTATE RIGHT
        5'b01111: begin
            Result =
                (A >> shift_amount) |
                (A << (32 - shift_amount));
        end

        // 17. SIGNED LESS THAN
        5'b10000: Result = ($signed(A) < $signed(B));

        // 18. UNSIGNED LESS THAN
        5'b10001: Result = (A < B);

        // 19. SIGNED GREATER THAN
        5'b10010: Result = ($signed(A) > $signed(B));

        // 20. UNSIGNED GREATER THAN
        5'b10011: Result = (A > B);

        // 21. EQUAL
        5'b10100: Result = (A == B);

        // 22. NOT EQUAL
        5'b10101: Result = (A != B);

        // 23. LESS THAN OR EQUAL
        5'b10110: Result = ($signed(A) <= $signed(B));

        // 24. GREATER THAN OR EQUAL
        5'b10111: Result = ($signed(A) >= $signed(B));

        default: begin
            Result = 32'b0;
            Carry = 1'b0;
            Overflow = 1'b0;
        end

    endcase

end

assign Zero = (Result == 32'b0);

assign Negative = Result[31];

endmodule