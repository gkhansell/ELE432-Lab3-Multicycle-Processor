module mem (
    input  logic        clk, we,
    input  logic [31:0] a, wd,
    output logic [31:0] rd
);
    // 64 adet 32-bitlik bellek alaný (RISC-V programýmýz için yeterli)
    logic [31:0] RAM[63:0]; 

    // Simülasyon baþlarken program kodunu belleðe yükle 
    initial begin
        $readmemh("riscvtest.txt", RAM); 
    end

    // Okuma iþlemi (Word-aligned olduðu için adresin son 2 bitini atýyoruz: a[31:2])
    assign rd = RAM[a[31:2]]; 

    // Yazma iþlemi (Sadece saat vuruþunda ve we (MemWrite) 1 ise)
    always_ff @(posedge clk) begin
        if (we) RAM[a[31:2]] <= wd;
    end
endmodule