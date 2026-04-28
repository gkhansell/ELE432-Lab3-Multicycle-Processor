module mainfsm(
    input  logic       clk, reset,
    input  logic [6:0] op,
    output logic       Branch, PCUpdate,
    output logic       RegWrite, MemWrite, IRWrite,
    output logic [1:0] ResultSrc, ALUSrcB, ALUSrcA,
    output logic       AdrSrc,
    output logic [1:0] ALUOp
);

    typedef enum logic [3:0] {
        S0_FETCH, S1_DECODE, S2_MEMADR, S3_MEMREAD, S4_MEMWB,
        S5_MEMWRITE, S6_EXECUTER, S7_ALUWB, S8_EXECUTEI,
        S9_JAL, S10_BEQ
    } statetype;

    statetype state, nextstate;

    // Durum Kaydedicisi
    always_ff @(posedge clk, posedge reset)
        if (reset) state <= S0_FETCH;
        else       state <= nextstate;

    // Sonraki Durum ve Çýkýþ Mantýðý
    always_comb begin
        // Varsayýlan deðerler (Don't care durumlarý 0 yapýldý)
        {Branch, PCUpdate, RegWrite, MemWrite, IRWrite, AdrSrc} = 6'b000000;
        {ResultSrc, ALUSrcB, ALUSrcA, ALUOp} = 8'b00000000;
        nextstate = S0_FETCH;

        case (state)
            S0_FETCH: begin 
                AdrSrc = 1'b0; IRWrite = 1'b1; ALUSrcA = 2'b00; 
                ALUSrcB = 2'b10; ALUOp = 2'b00; ResultSrc = 2'b10; 
                PCUpdate = 1'b1;
                nextstate = S1_DECODE;
            end
            S1_DECODE: begin
                ALUSrcA = 2'b01; ALUSrcB = 2'b01; ALUOp = 2'b00;
                case (op) 
                    7'b0000011: nextstate = S2_MEMADR;   // lw
                    7'b0100011: nextstate = S2_MEMADR;   // sw
                    7'b0110011: nextstate = S6_EXECUTER; // R-type
                    7'b0010011: nextstate = S8_EXECUTEI; // I-type ALU
                    7'b1101111: nextstate = S9_JAL;      // jal
                    7'b1100011: nextstate = S10_BEQ;     // beq
                    default:    nextstate = S0_FETCH;
                endcase
            end
            S2_MEMADR: begin
                ALUSrcA = 2'b10; ALUSrcB = 2'b01; ALUOp = 2'b00;
                if (op == 7'b0000011) nextstate = S3_MEMREAD;
                else                  nextstate = S5_MEMWRITE;
            end
            S3_MEMREAD: begin 
                ResultSrc = 2'b00; AdrSrc = 1'b1;
                nextstate = S4_MEMWB;
            end
            S4_MEMWB: begin
                ResultSrc = 2'b01; RegWrite = 1'b1;
                nextstate = S0_FETCH;
            end
            S5_MEMWRITE: begin
                ResultSrc = 2'b00; AdrSrc = 1'b1; MemWrite = 1'b1;
                nextstate = S0_FETCH;
            end
            S6_EXECUTER: begin
                ALUSrcA = 2'b10; ALUSrcB = 2'b00; ALUOp = 2'b10;
                nextstate = S7_ALUWB;
            end
            S7_ALUWB: begin 
                ResultSrc = 2'b00; RegWrite = 1'b1;
                nextstate = S0_FETCH;
            end
            S8_EXECUTEI: begin
                ALUSrcA = 2'b10; ALUSrcB = 2'b01; ALUOp = 2'b10;
                nextstate = S7_ALUWB;
            end
            S9_JAL: begin 
                ALUSrcA = 2'b01; ALUSrcB = 2'b10; ALUOp = 2'b00;
                ResultSrc = 2'b00; PCUpdate = 1'b1;
                nextstate = S7_ALUWB;
            end
            S10_BEQ: begin 
                ALUSrcA = 2'b10; ALUSrcB = 2'b00; ALUOp = 2'b01;
                ResultSrc = 2'b00; Branch = 1'b1;
                nextstate = S0_FETCH;
            end
        endcase
    end
endmodule