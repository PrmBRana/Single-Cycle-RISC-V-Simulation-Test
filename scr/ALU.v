`default_nettype none
module ALU(
    input  wire [31:0] ScrA,
    input  wire [31:0] ScrB,
    input  wire [3:0]  ALUControl,  // R-type
    input  wire        ALUScr,
    input  wire [3:0]  ALU_I,       // I-type
    input  wire [2:0]  ALU_S,       // S-type
    input  wire [2:0]  ALU_B,       // B-type
    output reg  [31:0] ALUResult,
    output reg         Zero,
    output reg         BranchTaken
);
    always @(*) begin
        ALUResult = 32'b0;
        BranchTaken = 0; // default
        Zero = 0;

        // ---- R-type ----
        if (ALUScr == 0) begin
            case (ALUControl)
                4'b0000: ALUResult = ScrA & ScrB;
                4'b0001: ALUResult = ScrA | ScrB;
                4'b0010: ALUResult = ScrA + ScrB;
                4'b0011: ALUResult = ScrA - ScrB;
                4'b0100: ALUResult = ScrA ^ ScrB;
                4'b0101: ALUResult = ScrA << ScrB[4:0];
                4'b0110: ALUResult = ScrA >> ScrB[4:0];
                4'b0111: ALUResult = $signed(ScrA) >>> ScrB[4:0];
                4'b1000: ALUResult = ($signed(ScrA) < $signed(ScrB)) ? 32'd1 : 32'd0;
                4'b1001: ALUResult = (ScrA < ScrB) ? 32'd1 : 32'd0;
            endcase
                    // ---- Branch comparison ----
            case(ALU_B)
                3'b000: BranchTaken = (ScrA == ScrB);       // BEQ
                3'b001: BranchTaken = (ScrA != ScrB);       // BNE
                3'b010: BranchTaken = ($signed(ScrA) < $signed(ScrB)); // BLT
                3'b011: BranchTaken = ($signed(ScrA) >= $signed(ScrB));// BGE
                3'b100: BranchTaken = (ScrA < ScrB);        // BLTU
                3'b101: BranchTaken = (ScrA >= ScrB);       // BGEU
                default: BranchTaken = 0;
            endcase
        end
        // ---- I-type ----
        else if (ALUScr == 1) begin
            case (ALU_I)
                4'b0000: ALUResult = ScrA + ScrB;
                4'b0001: ALUResult = ScrA ^ ScrB;
                4'b0010: ALUResult = ScrA | ScrB;
                4'b0011: ALUResult = ScrA & ScrB;
                4'b0100: ALUResult = ScrA << ScrB[4:0];
                4'b0101: ALUResult = ScrA >> ScrB[4:0];
                4'b0110: ALUResult = $signed(ScrA) >>> ScrB[4:0];
                4'b0111: ALUResult = ($signed(ScrA) < $signed(ScrB)) ? 32'd1 : 32'd0;
                4'b1000: ALUResult = (ScrA < ScrB) ? 32'd1 : 32'd0;
            endcase
                    // ---- S-type address calculation ----
            case (ALU_S)
                3'b000: ALUResult = ScrA + ScrB; // SB
                3'b001: ALUResult = ScrA + ScrB; // SH
                3'b010: ALUResult = ScrA + ScrB; // SW
            endcase
        end
        Zero = (ALUResult == 32'b0);
    end
endmodule
`default_nettype wire
