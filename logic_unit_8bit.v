module logic_unit_8bit (
    input [7:0] A,
    input [7:0] B,
    input [2:0] sel,    // Selector: 00-AND, 01-OR, 10-XOR, 11-NOT
    output reg [7:0] out
);

    always @(*) begin
        case(sel)
            3'b010: out = A & B;      // AND bit cu bit
            3'b011: out = A | B;      // OR bit cu bit
            3'b100: out = A ^ B;      // XOR bit cu bit
            3'b101: out = A << 1;     // LEFT SHIFT
	    3'b110: out = A >> 1;     //RIGHT SHIFT
            default: out = 8'b0;
        endcase
    end

endmodule