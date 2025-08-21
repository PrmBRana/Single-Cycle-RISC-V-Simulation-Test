`default_nettype none
module Program_Counter(
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] PCNext,  // next PC comes from outside
    output reg  [31:0] PC       // current PC
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            PC <= 32'd0;
        else
            PC <= PCNext;
    end
endmodule
`default_nettype wire
