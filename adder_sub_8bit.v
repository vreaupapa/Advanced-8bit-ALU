module adder_sub_8bit (
	input [7:0] A,
	input [7:0] B,
	input ctrl,   // 0 pentru adunare, 1 pentru scadere
	output [7:0] S,
	output cout,
	output V    //flag overflow
);

wire [7:0] B_xor;//B ul dupa ce trece prin XOR wordgate
wire [8:0] C;	//Vector pentru transporturi

assign C[0] = ctrl; //carry in

//generam cele 8 celule folosind loop cu generate

genvar i;
generate
	for (i = 0; i < 8; i= i + 1) begin : fa_loop
	//Daca ctrl=1, B[i] devine negat
		assign B_xor[i] = B[i] ^ ctrl;
		
		full_adder fa_inst (
			.a(A[i]),
			.b(B_xor[i]),
			.cin(C[i]),
			.sum(S[i]),
			.cout(C[i+1])
		);
	end
endgenerate

assign cout = C[8];

//Overflow ul pt numere cu semn
assign V = C[8] ^ C[7];

endmodule