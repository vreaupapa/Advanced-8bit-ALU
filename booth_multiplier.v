module booth_multiplier (
    input clk,
    input reset,
    input start,
    input [7:0] M_in, // Deînmultitul
    input [7:0] Q_in, // Multiplicatorul
    output reg [15:0] product,
    output reg done
);

    // Folosim 9 biti pentru a putea stoca în siguran?? +/- 2M fara overflow la semn
    reg signed [8:0] A; 
    reg signed [8:0] M;
    reg [7:0] Q;
    reg Q_1;
    reg [2:0] count;
    
    // Definirea starilor FSM
    parameter IDLE = 3'b000, INIT = 3'b001, EVAL = 3'b010, 
              SHIFT = 3'b011, DONE = 3'b100;
    reg [2:0] state;

    // Fereastra de 3 biti pentru decizia algoritmului Radix-4
    wire [2:0] booth_bits = {Q[1], Q[0], Q_1};

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            done <= 0;
            product <= 0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 0;
                    if (start) state <= INIT;
                end

                INIT: begin
                    A <= 9'b0;
                    M <= {M_in[7], M_in}; // Sign-extend pentru M la 9 bi?i
                    Q <= Q_in;
                    Q_1 <= 0;
                    count <= 0;
                    state <= EVAL;
                end

                EVAL: begin
                    // Logica de adunare/scadere specifica Modified Booth
                    case (booth_bits)
                        3'b000, 3'b111: A <= A;                   // +0
                        3'b001, 3'b010: A <= A + M;               // +M
                        3'b011:         A <= A + (M << 1);        // +2M
                        3'b100:         A <= A - (M << 1);        // -2M
                        3'b101, 3'b110: A <= A - M;               // -M
                    endcase
                    state <= SHIFT;
                end

                SHIFT: begin
                    // Shift Arithmetic Right cu 2 pozitii pe întregul bloc [A, Q, Q_1]
                    // Pastram bitul de semn al lui A (A[8]) duplicat de doua ori
                    A <= {A[8], A[8], A[8:2]};
                    Q <= {A[1:0], Q[7:2]};
                    Q_1 <= Q[1];
                    
                    // Verificam daca am terminat cele 4 iteratii
                    if (count == 3) begin
                        state <= DONE;
                    end else begin
                        count <= count + 1;
                        state <= EVAL;
                    end
                end

                DONE: begin
                    // Concatenam rezultatul (ignoram al 9-lea bit de semn din A)
                    product <= {A[7:0], Q}; 
                    done <= 1;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule