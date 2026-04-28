module alu(
    input  logic [31:0] a, b,
    input  logic [2:0]  alucontrol,
    output logic [31:0] result,
    output logic        zero
);
    logic [31:0] condinvb, sum;

    // Çýkarma veya SLT iþlemi için B'nin tersini alma
    assign condinvb = alucontrol[2] ? ~b : b;
    assign sum = a + condinvb + alucontrol[2];

    always_comb begin
        case (alucontrol)
            3'b010: result = sum;         // add
            3'b110: result = sum;         // sub
            3'b000: result = a & b;       // and
            3'b001: result = a | b;       // or
            3'b111: result = (a[31] != b[31]) ? (a[31] > b[31]) : sum[31]; // slt
            default: result = 32'bx;
        endcase
    end

    assign zero = (result == 32'b0);
endmodule