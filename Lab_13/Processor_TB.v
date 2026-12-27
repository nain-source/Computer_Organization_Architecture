module tb_processor();
reg clk;
reg reset;

wire [31:0] pc;
wire [31:0] inst;
wire [31:0] alu_result;
wire [31:0] wb;

processor_top DUT(clk, reset, pc, inst, alu_result, wb);
always #5 clk = ~clk;

wire [31:0] pc4;
wire [31:0] next_pc;
wire [31:0] target;

assign pc4     = DUT.DP.pc4;
assign next_pc = DUT.DP.next_pc;
assign target  = DUT.DP.target;

wire [6:0] opcode;
wire [2:0] funct3;
wire [6:0] funct7;

assign opcode = inst[6:0];
assign funct3 = inst[14:12];
assign funct7 = inst[31:25];

wire PCSel, RegWEn, BrUn, ASel, BSel, MemRW, BrEq, BrLT;
wire [2:0] ImmSel;
wire [3:0] ALUSel;
wire [1:0] WBSel;

assign PCSel  = DUT.PCSel;
assign RegWEn = DUT.RegWEn;
assign BrUn   = DUT.BrUn;
assign ASel   = DUT.ASel;
assign BSel   = DUT.BSel;
assign MemRW  = DUT.MemRW;
assign BrEq   = DUT.BrEq;
assign BrLT   = DUT.BrLT;
assign ImmSel = DUT.ImmSel;
assign ALUSel = DUT.ALUSel;
assign WBSel  = DUT.WBSel;

wire [4:0] rs1, rs2, rd;
wire [31:0] DataA;
wire [31:0] DataB;

assign rs1 = inst[19:15];
assign rs2 = inst[24:20];
assign rd  = inst[11:7];

assign DataA = DUT.DP.DataA;
assign DataB = DUT.DP.DataB;

wire [31:0] Imm;
assign Imm = DUT.DP.Imm;

wire [31:0] ALU_A;
wire [31:0] ALU_B;
wire alu_zero;

assign ALU_A    = DUT.DP.ALU_A;
assign ALU_B    = DUT.DP.ALU_B;
assign alu_zero = DUT.DP.alu_zero;

wire [31:0] Mem_Data;
wire [31:0] i_addr;
wire [31:0] i_data;
wire [9:0] widx;
wire [1:0] boff;
wire [31:0] word;
wire [31:0] wnew;

assign Mem_Data = DUT.DP.Mem_Data;
assign i_addr   = DUT.DP.DMEM.i_addr;
assign i_data   = DUT.DP.DMEM.i_data;
assign widx     = DUT.DP.DMEM.widx;
assign boff     = DUT.DP.DMEM.boff;
assign word     = DUT.DP.DMEM.word;
assign wnew     = DUT.DP.DMEM.wnew;

wire [31:0] x0, x1, x2, x3, x4, x5, x6, x7;
wire [31:0] x8, x9, x10, x11, x12, x13, x14, x15;
wire [31:0] x16, x17, x18, x19, x20, x21, x22, x23;
wire [31:0] x24, x25, x26, x27, x28, x29, x30, x31;

assign x0  = DUT.DP.RF.q0;
assign x1  = DUT.DP.RF.reg1.Q;
assign x2  = DUT.DP.RF.reg2.Q;
assign x3  = DUT.DP.RF.reg3.Q;
assign x4  = DUT.DP.RF.reg4.Q;
assign x5  = DUT.DP.RF.reg5.Q;
assign x6  = DUT.DP.RF.reg6.Q;
assign x7  = DUT.DP.RF.reg7.Q;
assign x8  = DUT.DP.RF.reg8.Q;
assign x9  = DUT.DP.RF.reg9.Q;
assign x10 = DUT.DP.RF.reg10.Q;
assign x11 = DUT.DP.RF.reg11.Q;
assign x12 = DUT.DP.RF.reg12.Q;
assign x13 = DUT.DP.RF.reg13.Q;
assign x14 = DUT.DP.RF.reg14.Q;
assign x15 = DUT.DP.RF.reg15.Q;
assign x16 = DUT.DP.RF.reg16.Q;
assign x17 = DUT.DP.RF.reg17.Q;
assign x18 = DUT.DP.RF.reg18.Q;
assign x19 = DUT.DP.RF.reg19.Q;
assign x20 = DUT.DP.RF.reg20.Q;
assign x21 = DUT.DP.RF.reg21.Q;
assign x22 = DUT.DP.RF.reg22.Q;
assign x23 = DUT.DP.RF.reg23.Q;
assign x24 = DUT.DP.RF.reg24.Q;
assign x25 = DUT.DP.RF.reg25.Q;
assign x26 = DUT.DP.RF.reg26.Q;
assign x27 = DUT.DP.RF.reg27.Q;
assign x28 = DUT.DP.RF.reg28.Q;
assign x29 = DUT.DP.RF.reg29.Q;
assign x30 = DUT.DP.RF.reg30.Q;
assign x31 = DUT.DP.RF.reg31.Q;

initial begin
    clk = 0;
    reset = 1;

    #6;
    reset = 0;

    #2000;

    $stop;
end

endmodule
