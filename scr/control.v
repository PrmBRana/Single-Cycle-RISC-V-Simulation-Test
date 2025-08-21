`default_nettype none
module Control(
    input  wire [6:0] Opcode,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    input  wire zero,
    output reg  PCSCR,
    output reg  RESULTSCR,
    output reg  MEMWRITE,
    output reg  [3:0] ALUCONTROL,
    output reg  [3:0] ALU_ITYP,
    output reg  [2:0] STyp_out,
    output reg  [3:0] BTyp_out,
    output reg  ALUSCR,
    output reg  REGWRITE,
    output reg  [1:0] ImmScr
);
    reg [3:0] Control_Out;
    reg [3:0] ITyp_out;
    reg [2:0] STyp_o;
    reg [3:0] BTyp_o;

    always @(*) begin
        // defaults
        PCSCR = 0;
        RESULTSCR = 0;
        MEMWRITE = 0;
        ALUSCR = 0;
        REGWRITE = 0;
        ALUCONTROL = 4'b0000;
        ALU_ITYP   = 4'b0000;
        STyp_out = 3'b000;
        BTyp_out = 4'b0000;
        ImmScr = 0;

        // ---- R-type ----
        case ({Opcode, funct7, funct3})
            {7'b0110011, 7'b0000000, 3'b000}: Control_Out = 4'b0010; // ADD
            {7'b0110011, 7'b0100000, 3'b000}: Control_Out = 4'b0011; // SUB
            {7'b0110011, 7'b0000000, 3'b110}: Control_Out = 4'b0001; // OR
            {7'b0110011, 7'b0000000, 3'b111}: Control_Out = 4'b0000; // AND
            {7'b0110011, 7'b0000000, 3'b100}: Control_Out = 4'b0100; // XOR
            {7'b0110011, 7'b0000000, 3'b001}: Control_Out = 4'b0101; // SLL
            {7'b0110011, 7'b0000000, 3'b101}: Control_Out = 4'b0110; // SRL
            {7'b0110011, 7'b0100000, 3'b101}: Control_Out = 4'b0111; // SRA
            {7'b0110011, 7'b0000000, 3'b010}: Control_Out = 4'b1000; // SLT
            {7'b0110011, 7'b0000000, 3'b011}: Control_Out = 4'b1001; // SLTU
            default: Control_Out = 4'b0000;
        endcase

        // ---- I-type ----
        case ({Opcode, funct3})
            {7'b0010011, 3'b000}: ITyp_out = 4'b0000; // ADDI
            {7'b0010011, 3'b100}: ITyp_out = 4'b0001; // XORI
            {7'b0010011, 3'b110}: ITyp_out = 4'b0010; // ORI
            {7'b0010011, 3'b111}: ITyp_out = 4'b0011; // ANDI
            {7'b0010011, 3'b001}: ITyp_out = 4'b0100; // SLLI
            {7'b0010011, 3'b101}: ITyp_out = (funct7 == 7'b0100000) ? 4'b0110 : 4'b0101; // SRAI or SRLI
            {7'b0010011, 3'b010}: ITyp_out = 4'b0111; // SLTI
            {7'b0010011, 3'b011}: ITyp_out = 4'b1000; // SLTIU
            //load instruction
                // ---- Load instructions ----
            {7'b0000011, 3'b000}: ITyp_out = 4'b0000; // LB
            {7'b0000011, 3'b001}: ITyp_out = 4'b0000; // LH
            {7'b0000011, 3'b010}: ITyp_out = 4'b0000; // LW
            {7'b0000011, 3'b100}: ITyp_out = 4'b0000; // LBU
            {7'b0000011, 3'b101}: ITyp_out = 4'b0000; // LHU
            default: ITyp_out = 4'b0000;
        endcase
        //--------S Type-------
        case({Opcode, funct3})
            {7'b0100011, 3'b000}: STyp_o = 3'b000; //sb
            {7'b0100011, 3'b001}: STyp_o = 3'b001; //sh
            {7'b0100011, 3'b010}: STyp_o = 3'b010; //sw
        endcase
        //--------Branch Type----------
        case({Opcode, funct3})
            {7'b1100011, 3'b000}: BTyp_o = 3'b000; //beq (equal to)
            {7'b1100011, 3'b001}: BTyp_o = 3'b001; //bne (not equal to)
            {7'b1100011, 3'b100}: BTyp_o = 3'b010; //blt (less than {signed})
            {7'b1100011, 3'b101}: BTyp_o = 3'b011; //bge (greater than {signed})
            {7'b1100011, 3'b110}: BTyp_o = 3'b100; //bltu (less than {unsigned})
            {7'b1100011, 3'b111}: BTyp_o = 3'b101; //bgeu (greater than (unsigned))
        endcase

        ALUCONTROL = Control_Out;
        ALU_ITYP   = ITyp_out;
        STyp_out = STyp_o;
        BTyp_out = BTyp_o;

        // ---- Control signals ----
        case (Opcode)
            7'b0110011: begin // R-type
                ALUSCR = 0; RESULTSCR = 0; REGWRITE = 1; MEMWRITE = 0; PCSCR = 0; ImmScr = 0;
            end
            7'b0010011: begin // I-type
                ALUSCR = 1; RESULTSCR = 0; REGWRITE = 1; MEMWRITE = 0; PCSCR = 0; ImmScr = 2'b00;
            end
            7'b0000011: begin // Load
                ALUSCR = 1; RESULTSCR = 1; REGWRITE = 1; MEMWRITE = 0; PCSCR = 0; ImmScr = 2'b00;
            end  
            7'b0100011: begin // Store
                ALUSCR = 1; RESULTSCR = 1; REGWRITE = 0; MEMWRITE = 1; PCSCR = 0; ImmScr = 2'b01;
            end
            7'b1100011: begin // Branch
                ALUSCR = 0; RESULTSCR = 0; REGWRITE = 0; MEMWRITE = 0; PCSCR = 1; ImmScr = 2'b10;
            end
        endcase
    end
endmodule
