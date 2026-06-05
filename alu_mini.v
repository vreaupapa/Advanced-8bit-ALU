module alu_mini (
    input [7:0] A,
    input [7:0] B,
    input [2:0] opcode, // Bit 2: Aritmetic(0)/Logic(1), Biti 1-0: Operatia specifica
    output [7:0] final_out
);
    wire [7:0] sum_out;
    wire [7:0] logic_out;
    
    // Instantiem Sumatorul (facem ctrl = opcode[0] pentru ADD/SUB)
    adder_sub_8bit adder_inst (
        .A(A), .B(B), .ctrl(opcode[0]), .S(sum_out)
    );
    
    // Instantiem Unitatea Logica
    logic_unit_8bit logic_inst (
        .A(A), .B(B), .sel(opcode[1:0]), .out(logic_out)
    );
    
    // MUX-ul final care alege intre Aritmetic si Logic
    assign final_out = (opcode[2] == 0) ? sum_out : logic_out;

endmodule