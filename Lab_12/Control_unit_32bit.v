module control_unit_rv32(clk, rst, i_inst, i_br_eq, i_br_lt,
                          PCSel, ImmSel, RegWEn, BrUn, BSel, ASel,
                          ALUSel, MemRW, WBSel);

input clk, rst;
input [31:0] i_inst;
input i_br_eq, i_br_lt;

output reg PCSel;
output reg [2:0] ImmSel;
output reg RegWEn, BrUn, BSel, ASel;
output reg [3:0] ALUSel;
output reg MemRW;
output reg [1:0] WBSel;

wire [6:0] opcode;
wire [2:0] funct3;
wire funct7_5;

assign opcode = i_inst[6:0];
assign funct3 = i_inst[14:12];
assign funct7_5 = i_inst[30];

reg [3:0] current_state, next_state;

parameter IDLE   = 4'b0000,
          R_TYPE = 4'b0001,
          I_TYPE = 4'b0010,
          LOAD   = 4'b0011,
          STORE  = 4'b0100,
          BRANCH = 4'b0101,
          JAL    = 4'b0110,
          JALR   = 4'b0111,
          LUI    = 4'b1000,
          AUIPC  = 4'b1001;

// State register
always @(posedge clk or posedge rst)
begin
    if (rst)
        current_state <= IDLE;
    else
        current_state <= next_state;
end

// Next state logic
always @*
begin
    case(opcode)
        7'b0110011: next_state = R_TYPE;
        7'b0010011: next_state = I_TYPE;
        7'b0000011: next_state = LOAD;
        7'b0100011: next_state = STORE;
        7'b1100011: next_state = BRANCH;
        7'b1101111: next_state = JAL;
        7'b1100111: next_state = JALR;
        7'b0110111: next_state = LUI;
        7'b0010111: next_state = AUIPC;
        default:    next_state = IDLE;
    endcase
end

// Output logic
always @*
begin
    PCSel = 0;
    ImmSel = 3'b000;
    RegWEn = 0;
    BrUn = 0;
    BSel = 0;
    ASel = 0;
    ALUSel = 4'b0000;
    MemRW = 0;
    WBSel = 2'b00;

    case(current_state)
        R_TYPE:
        begin
            RegWEn = 1;
            WBSel = 2'b01;
            case(funct3)
                3'b000:
                    if (funct7_5)
                        ALUSel = 4'b0001;
                    else
                        ALUSel = 4'b0000;
                3'b111: ALUSel = 4'b0010;
                3'b110: ALUSel = 4'b0011;
                3'b100: ALUSel = 4'b0100;
                3'b001: ALUSel = 4'b0101;
                3'b101:
                    if (funct7_5)
                        ALUSel = 4'b0111;
                    else
                        ALUSel = 4'b0110;
                3'b010: ALUSel = 4'b1000;
                3'b011: ALUSel = 4'b1001;
            endcase
        end

        I_TYPE:
        begin
            RegWEn = 1;
            ImmSel = 3'b000;
            BSel = 1;
            WBSel = 2'b01;
            case(funct3)
                3'b000: ALUSel = 4'b0000;
                3'b111: ALUSel = 4'b0010;
                3'b110: ALUSel = 4'b0011;
                3'b100: ALUSel = 4'b0100;
                3'b001: ALUSel = 4'b0101;
                3'b101:
                    if (funct7_5)
                        ALUSel = 4'b0111;
                    else
                        ALUSel = 4'b0110;
                3'b010: ALUSel = 4'b1000;
                3'b011: ALUSel = 4'b1001;
            endcase
        end

        LOAD:
        begin
            RegWEn = 1;
            ImmSel = 3'b000;
            BSel = 1;
            ALUSel = 4'b0000;
            MemRW = 0;
            WBSel = 2'b00;
        end

        STORE:
        begin
            ImmSel = 3'b001;
            BSel = 1;
            ALUSel = 4'b0000;
            MemRW = 1;
        end

        BRANCH:
        begin
            ImmSel = 3'b010;
            ASel = 1;
            BSel = 1;
            ALUSel = 4'b0000;
            case(funct3)
                3'b000: PCSel = i_br_eq;
                3'b001: PCSel = ~i_br_eq;
                3'b100: PCSel = i_br_lt;
                3'b101: PCSel = ~i_br_lt;
                3'b110:
                begin
                    BrUn = 1;
                    PCSel = i_br_lt;
                end
                3'b111:
                begin
                    BrUn = 1;
                    PCSel = ~i_br_lt;
                end
            endcase
        end

        JAL:
        begin
            PCSel = 1;
            ImmSel = 3'b100;
            RegWEn = 1;
            ASel = 1;
            BSel = 1;
            ALUSel = 4'b0000;
            WBSel = 2'b10;
        end

        JALR:
        begin
            PCSel = 1;
            ImmSel = 3'b000;
            RegWEn = 1;
            ASel = 0;
            BSel = 1;
            ALUSel = 4'b0000;
            WBSel = 2'b10;
        end

        LUI:
        begin
            RegWEn = 1;
            ImmSel = 3'b011;
            BSel = 1;
            ALUSel = 4'b1010;
            WBSel = 2'b01;
        end

        AUIPC:
        begin
            RegWEn = 1;
            ImmSel = 3'b011;
            ASel = 1;
            BSel = 1;
            ALUSel = 4'b0000;
            WBSel = 2'b01;
        end
    endcase
end

endmodule


module tb_control_unit_rv32;

reg clk, rst;
reg [31:0] i_inst;
reg i_br_eq, i_br_lt;

wire PCSel, RegWEn, BrUn, BSel, ASel, MemRW;
wire [2:0] ImmSel;
wire [3:0] ALUSel;
wire [1:0] WBSel;

control_unit_rv32 uut(
    clk, rst, i_inst, i_br_eq, i_br_lt,
    PCSel, ImmSel, RegWEn, BrUn, BSel, ASel,
    ALUSel, MemRW, WBSel
);

initial
begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial
begin
    rst = 1;
    i_inst = 32'b0;
    i_br_eq = 0;
    i_br_lt = 0;
    #12 rst = 0;

    @(negedge clk);
    i_inst = 32'h002081B3; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h402081B3; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h0020F1B3; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h00508193; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h4020D193; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h0040A183; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h0020A223; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h00208463; i_br_eq = 1; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h00208463; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h00209463; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h00209463; i_br_eq = 1; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h0020C463; i_br_eq = 0; i_br_lt = 1;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h0020D463; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h0020E463; i_br_eq = 0; i_br_lt = 1;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h0020F463; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h010000EF; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h004100E7; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h000010B7; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    @(negedge clk);
    i_inst = 32'h00001097; i_br_eq = 0; i_br_lt = 0;
    @(posedge clk); #1;

    $finish;
end

endmodule
