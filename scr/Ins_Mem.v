`default_nettype none
module Ins_Mem(
    input  wire [31:0] read_Address,
    output wire [31:0] Instruction_out
);

    reg [31:0] I_Mem[0:63];

    // Load program once at start
    initial begin
        I_Mem[0] = 32'h00000000; // NOP
        I_Mem[1] = 32'h019886b3; // add x13, x17, x25   (example R-type)
        I_Mem[2] = 32'h403402b3; // sub x5, x8, x3      (example R-type)
        I_Mem[3] = 32'h3e820293; //  addi x5 , x4,   1000 
        I_Mem[4] = 32'h00120283; // LB x8, 1(x4)
        I_Mem[5] = 32'h00712423; //SW x7, 8(x2)
        I_Mem[6] = 32'h00208863; //BEQ x1, x2, 16

    end

    // Word-aligned access
    assign Instruction_out = I_Mem[read_Address[31:2]];

endmodule
