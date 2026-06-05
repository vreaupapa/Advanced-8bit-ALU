module alu_8bit_top (
    input clk,
    input reset,
    input start,
    input [7:0] A,
    input [7:0] B,
    input [3:0] opcode,
    output reg [7:0] alu_out, // Modificat: rezultat strict pe 8 biti
    output reg alu_done,
    output Z,                 // FLAG: Zero
    output N,                 // FLAG: Negative
    output V                  // FLAG: Overflow
);

    // Fire pentru conectarea modulelor
    wire [7:0] sum_out;
    wire [7:0] logic_out;
    wire [15:0] booth_out;
    wire [7:0] srt_q, srt_r;
    wire booth_done, srt_done;
    
    // Fir special pentru a capta overflow-ul din sumatorul intern
    wire v_out_adder; 

    // 1. Sumator / Scazator
    adder_sub_8bit adder_inst (
        .A(A), 
        .B(B), 
        .ctrl(opcode[0]), 
        .S(sum_out), 
        .cout(),         // cout nu este cerut la iesirea ALU, il lasam neconectat
        .V(v_out_adder)  // Preluam flag-ul de overflow
    );

    // 2. Unitatea Logica
    logic_unit_8bit logic_inst (
        .A(A), 
        .B(B), 
        .sel(opcode[2:0]), // Modificat: trimitem 3 biti pentru a acoperi si Shift-urile
        .out(logic_out)
    );

    // 3. Inmultitor Booth Radix-4
    booth_multiplier booth_inst (
        .clk(clk), 
        .reset(reset), 
        .start(start && (opcode == 4'b1000)),
        .M_in(A), 
        .Q_in(B), 
        .product(booth_out), 
        .done(booth_done)
    );

    // 4. Impartitor SRT
    srt_divider srt_inst (
        .clk(clk), 
        .reset(reset), 
        .start(start && (opcode == 4'b1001)),
        .dividend(A), 
        .divisor(B), 
        .Q_final(srt_q), 
        .R_final(srt_r), 
        .done(srt_done)
    );

    // ==========================================
    // LOGICA DE SELECTIE (MUX FINAL)
    // ==========================================
    always @(*) begin
        case (opcode)
            4'b0000: begin alu_out = sum_out;        alu_done = 1'b1; end // ADD
            4'b0001: begin alu_out = sum_out;        alu_done = 1'b1; end // SUB
            
            // Operatii Logice si Shift
            4'b0010: begin alu_out = logic_out;      alu_done = 1'b1; end // AND
            4'b0011: begin alu_out = logic_out;      alu_done = 1'b1; end // OR  
            4'b0100: begin alu_out = logic_out;      alu_done = 1'b1; end // XOR 
            4'b0101: begin alu_out = logic_out;      alu_done = 1'b1; end // LEFT SHIFT
            4'b0110: begin alu_out = logic_out;      alu_done = 1'b1; end // RIGHT SHIFT
            
            // Operatii Complexe
            4'b1000: begin // MUL
                alu_out = booth_out[7:0]; // Trunchiem rezultatul la primii 8 biti
                alu_done = booth_done;
            end
            4'b1001: begin // DIV
                alu_out = srt_q;          // Rulam pe magistrala doar catul
                alu_done = srt_done;
            end
            default: begin
                alu_out = 8'b0;
                alu_done = 1'b0;
            end
        endcase
    end

    // LOGICA PENTRU FLAG-URI DE STATUS
    
    // Z: 1 daca rezultatul e complet 0
    assign Z = (alu_out == 8'b00000000) ? 1'b1 : 1'b0;
    
    // N: Bitul 7 dicteaza daca numarul este negativ
    assign N = alu_out[7];
    
    // V: Il trecem mai departe doar daca facem ADD sau SUB. 
    // Altfel, pt operatii logice sau inmultiri, fortam 0.
    assign V = (opcode == 4'b0000 || opcode == 4'b0001) ? v_out_adder : 1'b0;

endmodule