`default_nettype none
`timescale 1ns/1ns
module top(
    input  wire clk,
    input  wire reset
);

    // Buses
    wire [31:0] pc_top, pcnext_top, PCPlus4_top, PCTarget_top;
    wire [31:0] Instruction, ImmExt_top, RD1_top, RD2_top, ScrB_top;
    wire [31:0] ALUResult_top, RD_top, WD_top;

    // Control signals
    wire [1:0] ImmScr_top;     // <-- 2 bits
    wire       ALUSCR_top, Regwrite_top, MemWrite_top, zero_top, ResultScr_top, PCScr_top, BranchTaken_top;
    wire [3:0] ALUCnt_top, ALU_I_TOP, ALU_B_TOP;     // <-- 3 bits
    wire [2:0] Styp_top;

    // Program Counter
    Program_Counter PC(
        .clk    (clk),
        .reset  (reset),
        .PCNext (pcnext_top), 
        .PC     (pc_top)
    );

    // PC + 4
    PC_incre PC_INC(
        .pc      (pc_top),
        .PCPlus4 (PCPlus4_top)
    );

    // PC target = PC + imm
    Adder add(
        .pc_1    (pc_top), 
        .imm_2   (ImmExt_top), 
        .PCTarget(PCTarget_top),
        .BranchTa (BranchTaken_top)
    );

    // Next PC mux
    Mux3 mux3(
        .PCScr   (PCScr_top),
        .A3      (PCPlus4_top),
        .B3      (PCTarget_top),
        .Mux3_PC (pcnext_top)
    );

    // Instruction memory (combinational, word-aligned inside the module)
    Ins_Mem IM(
        .read_Address   (pc_top),
        .Instruction_out(Instruction)
    );

    // Register file
    Reg_file RF(
        .clk         (clk),
        .reset       (reset),
        .A1          (Instruction[19:15]),
        .A2          (Instruction[24:20]),
        .A3          (Instruction[11:7]),
        .Regwrite    (Regwrite_top),
        .Write_data3 (WD_top),
        .Read_data1  (RD1_top),
        .Read_data2  (RD2_top)
    );

    // Control Unit (make sure Control has funct7 as [6:0] and ImmScr as [1:0])
    Control CNT(
        .Opcode     (Instruction[6:0]),
        .funct3     (Instruction[14:12]),
        .funct7     (Instruction[31:25]),   // 7 bits
        .zero       (zero_top),
        .PCSCR      (PCScr_top),
        .RESULTSCR  (ResultScr_top),
        .MEMWRITE   (MemWrite_top),
        .ALUCONTROL (ALUCnt_top),           // 3 bits
        .ALU_ITYP (ALU_I_TOP),
        .STyp_out (Styp_top),
        .BTyp_out (ALU_B_TOP),
        .ALUSCR     (ALUSCR_top),
        .REGWRITE   (Regwrite_top),
        .ImmScr     (ImmScr_top)            // 2 bits
    );

    // Immediate generator (expects ImmScr[1:0])
    imm IMM(
        .ImmScr     (ImmScr_top),
        .instruction(Instruction),
        .ImmExt     (ImmExt_top)
    );

    // ALU B mux (check port name spelling in your Mux1 module!)
    Mux1 mux1(
        .ALUScr  (ALUSCR_top),   // case-sensitive; match your module
        .A1      (RD2_top),
        .B1      (ImmExt_top),
        .Mux1_out(ScrB_top)
    );

    // ALU (expects 3-bit ALUControl)
    ALU alu(
        .ScrA       (RD1_top),
        .ScrB       (ScrB_top),
        .ALUControl (ALUCnt_top),
        .ALUScr (ALUSCR_top),
        .ALUResult  (ALUResult_top),
        .ALU_I (ALU_I_TOP),
        .ALU_B (ALU_B_TOP),
        .ALU_S (Styp_top),
        .Zero       (zero_top),
        .BranchTaken (BranchTaken_top)
    );

    // Data Memory
    Data_mem DM(
        .clk        (clk),
        .reset      (reset),
        .MemWrite   (MemWrite_top),
        .Address    (ALUResult_top),
        .Write_data (RD2_top),
        .func3 (Instruction[14:12]),
        .ReadData   (RD_top)
    );

    // Writeback mux
    Mux2 MUX2(
        .ResultScr (ResultScr_top),
        .A2        (ALUResult_top),
        .B2        (RD_top),
        .Result_mx2(WD_top)
    );

endmodule
