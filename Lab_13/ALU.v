module ALU_32bit(input [31:0] A, B, input [3:0] alu_op,
                 output reg [31:0] result, output reg zero);

always @(*) begin
    result = 32'b0;

    case (alu_op)
        4'b0000: result = A + B;
        4'b0001: result = A - B;
        4'b0010: result = A << B[4:0];
        4'b0011: result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
        4'b0100: result = (A < B) ? 32'd1 : 32'd0;
        4'b0101: result = A ^ B;
        4'b0110: result = A >> B[4:0];
        4'b0111: result = $signed(A) >>> B[4:0];
        4'b1000: result = A | B;
        4'b1001: result = A & B;
        4'b1010: result = B;
        default: result = 32'b0;
    endcase

    zero = (result == 32'b0);
end

endmodule
