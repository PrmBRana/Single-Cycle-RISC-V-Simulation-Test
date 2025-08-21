`default_nettype none
//if ALUScr is 0 then it passes  
module Mux1(
    ALUScr,
    A1,
    B1,
    Mux1_out
);
input wire ALUScr;
input wire [31:0] A1, B1;
output wire [31:0] Mux1_out;
 
 assign Mux1_out = (ALUScr==1'b0) ? A1 : B1;
 endmodule
//Result
 module Mux2(
    ResultScr,
    A2,
    B2,
    Result_mx2
);
input ResultScr;
input [31:0] A2, B2;
output [31:0] Result_mx2;
 
 assign Result_mx2 = (ResultScr==1'b0) ? A2 : B2;
 endmodule
//next instruction
 module Mux3(
    PCScr,
    A3,
    B3,
    Mux3_PC
);
input PCScr;
input [31:0] A3, B3;
output [31:0] Mux3_PC;
 
 assign Mux3_PC = (PCScr==1'b0) ? A3 : B3;
 endmodule

 //AND Logic
//  module AND_logic(
//     branch, 
//     zero, 
//     and_out

//  );
//  input branch, zero;
//  output and_out;

//  assign and_out = branch & zero;
//  endmodule

 //Adder
module Adder(
    input  wire [31:0] pc_1,
    input  wire [31:0] imm_2,
    input  wire        BranchTa,
    output wire [31:0] PCTarget
);

assign PCTarget = BranchTa ? (pc_1 + imm_2) : (pc_1 + 32'd4);

endmodule
`default_nettype wire


