module datapath_top(
    input clk,
    input reset,
    input PCSel,
    input RegWEn,
    input BrUn,
    input ASel,
    input BSel,
    input [3:0] ALUSel,
    input MemRW,
    input [2:0] ImmSel,
    input [1:0] WBSel,
    output [31:0] pc,
    output [31:0] inst,
    output [31:0] alu_result,
    output [31:0] wb,
    output BrEq,
    output BrLT
);
wire [31:0] pc4;
wire [31:0] next_pc;
wire [31:0] target;
wire [31:0] DataA;
wire [31:0] DataB;
wire [31:0] Imm;
wire [31:0] ALU_A;
wire [31:0] ALU_B;
wire [31:0] Mem_Data;
wire        alu_zero;

assign target = {alu_result[31:1], 1'b0};

program_counter PC(clk, reset, next_pc, pc);
pc_adder PC_Adder(pc, pc4);
pc_mux PC_MUX(pc4, target, PCSel, next_pc);
instruction_memory IMEM(pc, inst);

register_file_32x32 RF(
    clk, reset, inst[19:15], DataA, inst[24:20], DataB,
    inst[11:7], wb, RegWEn
);

immediate_generator Imm_Gen(inst, ImmSel, Imm);
Branch_comparator Branch_Comp(DataA, DataB, BrUn, BrEq, BrLT);
alu_mux_a ALU_MUX_A(DataA, pc, ASel, ALU_A);
alu_mux_b ALU_MUX_B(DataB, Imm, BSel, ALU_B);
ALU_32bit ALU(ALU_A, ALU_B, ALUSel, alu_result, alu_zero);

data_memory DMEM(
    .i_clk(clk), .i_we(MemRW), .i_funct3(inst[14:12]),
    .i_addr(alu_result), .i_data(DataB), .o_data(Mem_Data)
);

writeback_mux WB_MUX(Mem_Data, alu_result, pc4, WBSel, wb);
endmodule
