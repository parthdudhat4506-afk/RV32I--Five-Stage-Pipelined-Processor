module pc_next_selector (

    input wire [31:0] pc_plus4,
    input wire [31:0] branch_target,
    input wire [31:0] jump_target,
    input wire [31:0] jalr_target,

    input wire [1:0] pc_select,

    output reg [31:0] next_pc

);

    always @(*) begin

        case (pc_select)

            2'b00:
                next_pc = pc_plus4;

            2'b01:
                next_pc = branch_target;

            2'b10:
                next_pc = jump_target;

            2'b11:
                next_pc = {jalr_target[31:1], 1'b0};

            default:
                next_pc = pc_plus4;

        endcase

    end

endmodule