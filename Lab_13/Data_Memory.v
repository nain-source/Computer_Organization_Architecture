module data_memory (
    input wire        i_clk,
    input wire        i_we,
    input wire [2:0]  i_funct3,
    input wire [31:0] i_addr,
    input wire [31:0] i_data,
    output reg [31:0] o_data
);

    reg [31:0] mem [0:1023];
    integer i;

    initial begin
        for (i = 0; i < 1024; i = i + 1)
            mem[i] = 32'b0;
    end

    wire [9:0]  widx;
    wire [1:0]  boff;
    wire [31:0] word;

    assign widx = i_addr[11:2];
    assign boff = i_addr[1:0];
    assign word = mem[widx];

    reg [31:0] wnew;
    always @(*) begin
        wnew = word;
        case (i_funct3[1:0])
            2'b00: case (boff)
                       2'd0: wnew[7:0]   = i_data[7:0];
                       2'd1: wnew[15:8]  = i_data[7:0];
                       2'd2: wnew[23:16] = i_data[7:0];
                       2'd3: wnew[31:24] = i_data[7:0];
                   endcase
            2'b01: if (boff[1]) wnew[31:16] = i_data[15:0];
                   else         wnew[15:0]  = i_data[15:0];
            default: wnew = i_data;
        endcase
    end

    always @(posedge i_clk) begin
        if (i_we == 1'b1)
            mem[widx] <= wnew;
    end

    reg [7:0]  b;
    reg [15:0] h;
    always @(*) begin
        case (boff)
            2'd0: b = word[7:0];
            2'd1: b = word[15:8];
            2'd2: b = word[23:16];
            default: b = word[31:24];
        endcase
        h = boff[1] ? word[31:16] : word[15:0];

        case (i_funct3)
            3'b000:  o_data = {{24{b[7]}},  b};
            3'b001:  o_data = {{16{h[15]}}, h};
            3'b010:  o_data = word;
            3'b100:  o_data = {24'b0, b};
            3'b101:  o_data = {16'b0, h};
            default: o_data = word;
        endcase
    end

endmodule
