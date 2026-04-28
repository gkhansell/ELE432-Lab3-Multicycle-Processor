module riscv(
    input  logic        clk, reset,
    input  logic [31:0] ReadData,
    output logic        MemWrite,
    output logic [31:0] DataAdr, WriteData
);

    logic [31:0] Instr;
    logic        Zero, PCWrite, AdrSrc, IRWrite, RegWrite;
    logic [1:0]  ResultSrc, ALUSrcA, ALUSrcB, ImmSrc;
    logic [2:0]  ALUControl;

    // Controller Modülü 
    controller c (
        .clk(clk), .reset(reset), 
        .op(Instr[6:0]), .funct3(Instr[14:12]), .funct7b5(Instr[30]), 
        .zero(Zero), .immsrc(ImmSrc),
        .alusrca(ALUSrcA), .alusrcb(ALUSrcB), .resultsrc(ResultSrc),
        .adrsrc(AdrSrc), .alucontrol(ALUControl), .irwrite(IRWrite),
        .pcwrite(PCWrite), .regwrite(RegWrite), .memwrite(MemWrite)
    );

    // Datapath Modülü
    datapath dp (
        .clk(clk), .reset(reset), 
        .PCWrite(PCWrite), .AdrSrc(AdrSrc), .IRWrite(IRWrite), 
        .ResultSrc(ResultSrc), .ALUSrcA(ALUSrcA), .ALUSrcB(ALUSrcB), 
        .ALUControl(ALUControl), .ImmSrc(ImmSrc), .RegWrite(RegWrite), 
        .ReadData(ReadData), .Zero(Zero),
        .Adr(DataAdr), .WriteData(WriteData), .Instr(Instr)
    );

endmodule