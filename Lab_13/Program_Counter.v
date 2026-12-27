module pc_adder(input [31:0] pc, output [31:0] pc4);
assign pc4 = pc + 32'd4;
endmodule

module pc_mux(input [31:0] pc4, input [31:0] target, input PCSel, output [31:0] pc_next);
assign pc_next = (PCSel == 1'b0) ? pc4 : target;
endmodule

module program_counter(input clk, input reset, input [31:0] next_pc, output reg [31:0] pc_out);
always @(posedge clk or posedge reset) begin
    if (reset)
        pc_out <= 32'b0;
    else
        pc_out <= next_pc;
end
endmodule
