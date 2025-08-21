`default_nettype none
module Reg_file(
    input  wire        clk,
    input  wire        reset,
    input  wire [4:0]  A1,
    input  wire [4:0]  A2,
    input  wire [4:0]  A3,
    input  wire        Regwrite,
    input  wire [31:0] Write_data3,
    output wire [31:0] Read_data1,
    output wire [31:0] Read_data2
);

    integer k;
    reg [31:0] Register [31:0];
    reg initialized = 0;  // initialize flag

    // Initialize registers after reset
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (k = 0; k < 32; k = k + 1)
                Register[k] <= 0;    // clear all regs
            initialized <= 0;
        end
        else if (!initialized) begin
            // preload values
            Register[1] <= 32'd1;   // x1
            Register[2] <= 32'd5;   // x2 same as x1
            for (k = 3; k < 32; k = k + 1)
                Register[k] <= k;   // x3..x31
            initialized <= 1;
        end
        else if (Regwrite && A3 != 5'd0) begin
            Register[A3] <= Write_data3;  // write enable
        end
    end

    // Combinational read ports
    assign Read_data1 = (A1 == 5'd0) ? 32'b0 : Register[A1];
    assign Read_data2 = (A2 == 5'd0) ? 32'b0 : Register[A2];

endmodule
