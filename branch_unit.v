module branch_unit (

    input wire [31:0] data_a,
    input wire [31:0] data_b,

    input wire [2:0] funct3,

    input wire branch,

    output reg branch_taken

);

    always @(*) begin

        branch_taken = 1'b0;

        if (branch) begin

            case (funct3)

                3'b000:
                    branch_taken = (data_a == data_b); // BEQ

                3'b001:
                    branch_taken = (data_a != data_b); // BNE

                3'b100:
                    branch_taken = ($signed(data_a) < $signed(data_b)); // BLT

                3'b101:
                    branch_taken = ($signed(data_a) >= $signed(data_b)); // BGE

                3'b110:
                    branch_taken = (data_a < data_b); // BLTU

                3'b111:
                    branch_taken = (data_a >= data_b); // BGEU

                default:
                    branch_taken = 1'b0;

            endcase

        end

    end

endmodule