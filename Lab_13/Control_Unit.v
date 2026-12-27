module main_decoder(
    input  [6:0] opcode,
    output reg [2:0] ImmSel,
    output reg       RegWEn,
    output reg       ASel,
    output reg       BSel,
    output reg       MemRW,
    output reg [1:0] WBSel,
    output reg       is_branch,
    output reg       is_jump,
    output reg [1:0] alu_type
);
always @(*) begin
    ImmSel = 3'b000; RegWEn = 1'b0; ASel = 1'b0; BSel = 1'b0;
    MemRW = 1'b0; WBSel = 2'b01; is_branch = 1'b0; is_jump = 1'b0;
    alu_type = 2'b00;

    case (opcode)
        7'b0110011: begin RegWEn = 1; alu_type = 2'b01; end
        7'b0010011: begin ImmSel = 3'b000; RegWEn = 1; BSel = 1; alu_type = 2'b10; end
        7'b0000011: begin ImmSel = 3'b000; RegWEn = 1; BSel = 1; WBSel = 2'b00; end
        7'b0100011: begin ImmSel = 3'b001; BSel = 1; MemRW = 1; end
        7'b1100011: begin ImmSel = 3'b010; ASel = 1; BSel = 1; is_branch = 1; end
        7'b1101111: begin ImmSel = 3'b100; RegWEn = 1; ASel = 1; BSel = 1; WBSel = 2'b10; is_jump = 1; end
        7'b1100111: begin ImmSel = 3'b000; RegWEn = 1; BSel = 1; WBSel = 2'b10; is_jump = 1; end
        7'b0110111: begin ImmSel = 3'b011; RegWEn = 1; BSel = 1; alu_type = 2'b11; end
        7'b0010111: begin ImmSel = 3'b011; RegWEn = 1; ASel = 1; BSel = 1; end
        default: ;
    endcase
end
endmodule

module alu_decoder(
    input  [1:0] alu_type,
    input  [2:0] funct3,
    input        funct7_5,
    output reg [3:0] ALUSel
);
always @(*) begin
    case (alu_type)
        2'b01, 2'b10: begin
            case (funct3)
                3'b000: ALUSel = (alu_type == 2'b01 && funct7_5) ? 4'b0001 : 4'b0000;
                3'b001: ALUSel = 4'b0010;
                3'b010: ALUSel = 4'b0011;
                3'b011: ALUSel = 4'b0100;
                3'b100: ALUSel = 4'b0101;
                3'b101: ALUSel = funct7_5 ? 4'b0111 : 4'b0110;
                3'b110: ALUSel = 4'b1000;
                3'b111: ALUSel = 4'b1001;
            endcase
        end
        2'b11:   ALUSel = 4'b1010;
        default: ALUSel = 4'b0000;
    endcase
end
endmodule

module branch_logic(
    input  is_branch, is_jump,
    input  [2:0] funct3,
    input  BrEq, BrLT,
    output reg PCSel,
    output     BrUn
);
assign BrUn = is_branch & funct3[1];

always @(*) begin
    PCSel = 1'b0;
    if (is_jump)
        PCSel = 1'b1;
    else if (is_branch) begin
        case (funct3)
            3'b000: PCSel =  BrEq;
            3'b001: PCSel = ~BrEq;
            3'b100: PCSel =  BrLT;
            3'b101: PCSel = ~BrLT;
            3'b110: PCSel =  BrLT;
            3'b111: PCSel = ~BrLT;
            default: PCSel = 1'b0;
        endcase
    end
end
endmodule

module control_unit(
    input  [31:0] inst,
    input         BrEq,
    input         BrLT,
    output        PCSel,
    output [2:0]  ImmSel,
    output        RegWEn,
    output        BrUn,
    output        ASel,
    output        BSel,
    output [3:0]  ALUSel,
    output        MemRW,
    output [1:0]  WBSel
);
wire is_branch, is_jump;
wire [1:0] alu_type;

main_decoder MD(.opcode(inst[6:0]), .ImmSel(ImmSel), .RegWEn(RegWEn),
                .ASel(ASel), .BSel(BSel), .MemRW(MemRW), .WBSel(WBSel),
                .is_branch(is_branch), .is_jump(is_jump), .alu_type(alu_type));

alu_decoder  AD(.alu_type(alu_type), .funct3(inst[14:12]),
                .funct7_5(inst[30]), .ALUSel(ALUSel));

branch_logic BL(.is_branch(is_branch), .is_jump(is_jump), .funct3(inst[14:12]),
                .BrEq(BrEq), .BrLT(BrLT), .PCSel(PCSel), .BrUn(BrUn));
endmodule
