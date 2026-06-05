`timescale 1ns / 1ps

module tb_alu_top();

    // Semnale de intrare (le controlam noi)
    reg clk;
    reg reset;
    reg start;
    reg [7:0] A;
    reg [7:0] B;
    reg [3:0] opcode;

    // Semnale de iesire (le citim de la ALU)
    wire [7:0] alu_out;
    wire alu_done;
    wire Z, N, V;

    // Instantiem ALU-ul tau (uut = Unit Under Test)
    alu_8bit_top uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .A(A),
        .B(B),
        .opcode(opcode),
        .alu_out(alu_out),
        .alu_done(alu_done),
        .Z(Z),
        .N(N),
        .V(V)
    );

    // Generam semnalul de ceas (tot la 5ns se inverseaza -> perioada 10ns)
    always #5 clk = ~clk;

    initial begin
        // Initializare sistem (resetam tot)
        clk = 0; reset = 1; start = 0;
        A = 0; B = 0; opcode = 0;

        // Asteptam 20ns si scoatem resetul
        #20 reset = 0;

        // TEST 1: Adunare (A + B)
        #10;
        A = 8'd50;          // 50 in zecimal
        B = 8'd20;          // 20 in zecimal
        opcode = 4'b0000;   // Codul pentru ADD
        // Ne asteptam ca alu_out sa fie 70

        // TEST 2: Inmultire Booth (A * B)
        #20;
        A = 8'd12;          // 12 in zecimal
        B = 8'd5;           // 5 in zecimal
        opcode = 4'b1000;   // Codul pentru MUL
        
        start = 1;          // Dam impulsul de start pentru inmultitor
        #10 start = 0;
        
        wait(alu_done == 1'b1); // Asteptam ca multiplicatorul sa termine
        // Ne asteptam ca alu_out sa fie 60

        // TEST 3: Shiftare la Stanga (A << 1)
        #20;
        A = 8'd15;          // 15 in zecimal
        opcode = 4'b0101;   // Codul pentru LEFT SHIFT
        // Ne asteptam ca alu_out sa fie 30 (15 * 2)

        // Oprim simularea
        #50 $stop;
    end
endmodule