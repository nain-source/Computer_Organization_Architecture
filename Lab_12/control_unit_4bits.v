module control_unit_4bit(clk, rst, opcode, alu_control, write_enable, select_data_source, pc_inc, clr);
input clk, rst;
input [2:0] opcode;
output reg [2:0] alu_control;
output reg write_enable, select_data_source, pc_inc, clr;

reg [1:0] current_state, next_state;

// State encoding: 00 = RESET, 01 = FETCH, 10 = DECODE, 11 = EXECUTE

// State register
always @(posedge clk or posedge rst)
begin
    if (rst)
        current_state <= 2'b00;
    else
        current_state <= next_state;
end

// Next state logic
always @*
begin
    case(current_state)
        2'b00: next_state = 2'b01;
        2'b01: next_state = 2'b10;
        2'b10: next_state = 2'b11;
        2'b11: next_state = 2'b01;
        default: next_state = 2'b00;
    endcase
end

// Output logic
always @*
begin
    alu_control = 3'b000;
    write_enable = 0;
    select_data_source = 0;
    pc_inc = 0;
    clr = 0;

    case(current_state)
        2'b00: begin
            clr = 1;
        end

        2'b01: begin
            clr = 0;
            pc_inc = 0;
            write_enable = 0;
        end

        2'b10: begin
            alu_control = opcode;
        end

        2'b11: begin
            write_enable = 1;
            select_data_source = 0;
            pc_inc = 1;
        end
    endcase
end

endmodule


module tb_control_unit_4bit;

reg clk, rst;
reg [2:0] opcode;
wire [2:0] alu_control;
wire write_enable, select_data_source, pc_inc, clr;

control_unit_4bit uut(
    clk, rst, opcode, alu_control,
    write_enable, select_data_source, pc_inc, clr
);

initial
begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial
begin
    rst = 1;
    opcode = 3'b000;
    #12 rst = 0;

    opcode = 3'b000; #40;
    opcode = 3'b001; #40;
    opcode = 3'b010; #40;
    opcode = 3'b011; #40;
    opcode = 3'b100; #40;
    opcode = 3'b101; #40;
    opcode = 3'b110; #40;
    opcode = 3'b111; #40;

    rst = 1; #10;
    rst = 0; #40;

    $finish;
end

endmodule
