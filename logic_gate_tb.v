`timescale 1ns/1ps

module logic_gates_tb;

    // Input signals
    reg A, B;

    // Output signals
    wire and_y, or_y, not_y;
    wire nand_y, nor_y, xor_y, xnor_y;

    // Gate instantiations
    and_gate G1 (.A(A), .B(B), .Y(and_y));

    or_gate G2 (.A(A), .B(B), .Y(or_y));

    not_gate G3 (.A(A), .Y(not_y));

    nand_gate G4 (.A(A), .B(B), .Y(nand_y));

    nor_gate G5 (.A(A), .B(B), .Y(nor_y));

    xor_gate G6 (.A(A), .B(B), .Y(xor_y));

    xnor_gate G7 (.A(A), .B(B), .Y(xnor_y));

    // Test procedure
    initial begin 
     $dumpfile("logic_gates.vcd");
$dumpvars(0, logic_gates_tb);

        $monitor("Time=%0t A=%b B=%b AND=%b OR=%b NOT=%b NAND=%b NOR=%b XOR=%b XNOR=%b",
                 $time, A, B, and_y, or_y, not_y,
                 nand_y, nor_y, xor_y, xnor_y);

        A = 0; B = 0;
        #10;

        A = 0; B = 1;
        #10;

        A = 1; B = 0;
        #10;

        A = 1; B = 1;
        #10;

        $finish;

    end

endmodule