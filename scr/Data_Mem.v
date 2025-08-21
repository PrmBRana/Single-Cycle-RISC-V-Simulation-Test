`default_nettype none
module Data_mem(
    input  wire        clk,
    input  wire        reset,
    input  wire        MemWrite,
    input  wire [31:0] Address,
    input  wire [31:0] Write_data,
    input  wire [2:0]  func3,
    output reg [31:0]  ReadData
);

    integer k;
    reg [31:0] D_Memory [63:0];

    // Write and Reset
    always @(posedge clk or posedge reset) begin
        if(reset) begin
            D_Memory[0] <= 32'd10;
            D_Memory[1] <= 32'd20;
            D_Memory[2] <= 32'd30;
            D_Memory[3] <= 32'd40;
            D_Memory[4] <= 32'd50;
            D_Memory[5] <= 32'd60;
            D_Memory[6] <= 32'd70;
            D_Memory[19] <= 32'd80;
            for(k = 8; k < 64; k = k + 1)
                D_Memory[k] <= 32'b0;
        end
        else if(MemWrite) begin
            // For now, always write full word
            D_Memory[Address[5:0]] <= Write_data;
        end
    end

    // Combinational read
    always @(*) begin
        case(func3)
            3'b000: ReadData = $signed(D_Memory[Address[5:0]][7:0]);      // LB
            3'b001: ReadData = $signed(D_Memory[Address[5:0]][15:0]);     // LH
            3'b010: ReadData = D_Memory[Address[5:0]];                    // LW
            3'b100: ReadData = {24'b0, D_Memory[Address[5:0]][7:0]};      // LBU
            3'b101: ReadData = {16'b0, D_Memory[Address[5:0]][15:0]};     // LHU
            default: ReadData = D_Memory[Address[5:0]];
        endcase
    end

endmodule
