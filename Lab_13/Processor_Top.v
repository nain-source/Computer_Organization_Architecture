module processor_top(
    input clk,
    input reset,
    output [31:0] pc,
    output [31:0] inst,
    output [31:0] alu_result,
    output [31:0] wb
);
wire PCSel, RegWEn, BrUn, ASel, BSel, MemRW, BrEq, BrLT;
wire [2:0] ImmSel;
wire [3:0] ALUSel;
wire [1:0] WBSel;

control_unit CU(
    .inst(inst), .BrEq(BrEq), .BrLT(BrLT),
    .PCSel(PCSel), .ImmSel(ImmSel), .RegWEn(RegWEn), .BrUn(BrUn),
    .ASel(ASel), .BSel(BSel), .ALUSel(ALUSel), .MemRW(MemRW), .WBSel(WBSel)
);

datapath_top DP(
    .clk(clk), .reset(reset),
    .PCSel(PCSel), .RegWEn(RegWEn), .BrUn(BrUn), .ASel(ASel), .BSel(BSel),
    .ALUSel(ALUSel), .MemRW(MemRW), .ImmSel(ImmSel), .WBSel(WBSel),
    .pc(pc), .inst(inst), .alu_result(alu_result), .wb(wb),
    .BrEq(BrEq), .BrLT(BrLT)
);
endmodule
