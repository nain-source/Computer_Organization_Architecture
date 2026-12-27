module alu_mux_a(input [31:0] A, input [31:0] PC, input ASel, output [31:0] ALU_A);
assign ALU_A = (ASel == 1'b0) ? A : PC;
endmodule

module alu_mux_b(input [31:0] B, input [31:0] Imm, input BSel, output [31:0] ALU_B);
assign ALU_B = (BSel == 1'b0) ? B : Imm;
endmodule

module writeback_mux(
    input [31:0] Mem_Data,
    input [31:0] ALU_Result,
    input [31:0] PC4,
    input [1:0] WBSel,
    output reg [31:0] wb
);
always @(*) begin
    case (WBSel)
        2'b00: wb = Mem_Data;
        2'b01: wb = ALU_Result;
        2'b10: wb = PC4;
        default: wb = 32'b0;
    endcase
end
endmodule
