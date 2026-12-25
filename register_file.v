module register_file (
    input wire clk,
    input wire reset,

    // Read Port 1
    input wire [4:0] read_reg1,
    output wire [31:0] read_data1,

    // Read Port 2
    input wire [4:0] read_reg2,
    output wire [31:0] read_data2,

    // Write Port
    input wire [4:0] write_reg,
    input wire [31:0] write_data,
    input wire reg_write
);

    // 32 registers, each 32 bits wide
    reg [31:0] registers [0:31];

    integer i;

    // Sequential logic: Reset and Write
    always @(posedge clk or posedge reset) begin

        // Asynchronous reset
        if (reset) begin
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'b0;
            end
        end

        else begin

            // Keep x0 permanently zero
            registers[0] <= 32'b0;

            // Write operation
            // x0 cannot be written
            if (reg_write && (write_reg != 5'd0)) begin
                registers[write_reg] <= write_data;
            end

        end
    end

    // Asynchronous Read Port 1
    assign read_data1 =
        (read_reg1 == 5'd0) ? 32'b0 :
        registers[read_reg1];

    // Asynchronous Read Port 2
    assign read_data2 =
        (read_reg2 == 5'd0) ? 32'b0 :
        registers[read_reg2];

endmodule