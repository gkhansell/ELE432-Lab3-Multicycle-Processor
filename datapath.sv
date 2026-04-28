module datapath(
    input  logic        clk, reset,
    input  logic        PCWrite, AdrSrc, IRWrite,
    input  logic [1:0]  ResultSrc, ALUSrcA, ALUSrcB,
    input  logic [2:0]  ALUControl,
    input  logic [1:0]  ImmSrc,
    input  logic        RegWrite,
    input  logic [31:0] ReadData,
    output logic        Zero,
    output logic [31:0] Adr, WriteData,
    output logic [31:0] Instr
);

    logic [31:0] PCNext, PC, OldPC;
    logic [31:0] Data, RD1, RD2, A;
    logic [31:0] SrcA, SrcB;
    logic [31:0] ALUResult, ALUOut, Result;
    logic [31:0] ImmExt;

    // --- PC ve Adres Mantýðý ---
    // Enable giriþli Flip-Flop'lar (Sadece PCWrite veya IRWrite 1 olduðunda güncellenir)
    flopenr #(32) pcreg (clk, reset, PCWrite, Result, PC);
    flopenr #(32) oldpcreg (clk, reset, IRWrite, PC, OldPC);
    
    // Belleðe gidecek adresi seçen MUX [cite: 343, 350, 347]
    mux2 #(32) adrmux (PC, Result, AdrSrc, Adr);

    // --- Bellek Çýkýþý Kaydedicileri ---
    flopenr #(32) instrreg (clk, reset, IRWrite, ReadData, Instr);
    flopr   #(32) datareg (clk, reset, ReadData, Data);

    // --- Yazmaç Öbeði (Register File) ve Sign Extension ---
    regfile rf (clk, RegWrite, Instr[19:15], Instr[24:20], Instr[11:7], Result, RD1, RD2);
    extend  ext (Instr[31:7], ImmSrc, ImmExt);

    // --- ALU Öncesi Ara Kaydediciler (A ve WriteData) ---
    flopr #(32) areg (clk, reset, RD1, A);
    flopr #(32) wdreg (clk, reset, RD2, WriteData);

    // --- ALU Giriþ MUX'larý ---
    mux3 #(32) srcamux (PC, OldPC, A, ALUSrcA, SrcA);
    mux3 #(32) srcbmux (WriteData, ImmExt, 32'd4, ALUSrcB, SrcB); // Þekil 1'e göre 00: WriteData, 01: ImmExt, 10: 4 [cite: 364, 371, 367]

    // --- ALU ve ALU Çýkýþ Kaydedicisi ---
    alu alu_unit (SrcA, SrcB, ALUControl, ALUResult, Zero);
    flopr #(32) aluoutreg (clk, reset, ALUResult, ALUOut);

    // --- Sonuç MUX'u (ResultSrc) ---
    mux3 #(32) resultmux (ALUOut, Data, ALUResult, ResultSrc, Result);

endmodule