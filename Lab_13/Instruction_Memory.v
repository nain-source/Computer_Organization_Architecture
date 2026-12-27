module instruction_memory(input [31:0] addr, output reg [31:0] instruction);
reg [31:0] memory [0:1023];
integer i;

initial begin
    for (i = 0; i < 1024; i = i + 1)
        memory[i] = 32'h00000013;
    $readmemh("RV32I_Full_Test.txt", memory);
end

always @(*) begin
    if (addr[31:12] == 20'b0)
        instruction = memory[addr[11:2]];
    else
        instruction = 32'h00000013;
end
endmodule
