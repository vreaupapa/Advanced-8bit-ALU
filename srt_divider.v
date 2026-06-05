module srt_divider (
    input clk,
    input reset,
    input start,
    input [7:0] dividend,
    input [7:0] divisor,
    output reg [7:0] Q_final,
    output reg [7:0] R_final,
    output reg done
);

    // Registrele de pe tabla: A(9), Q(8), Q_prime(8), M(8)
    reg [8:0] A;          
    reg [7:0] Q;          
    reg [7:0] Q_prime;    
    reg [7:0] M;          

    reg [3:0] count;      // CNT2 din schema
    reg [3:0] norm_count; // Pentru denormalizare rest

    parameter IDLE = 3'b000, INIT = 3'b001, NORMALIZE = 3'b010,
              SHIFT = 3'b011, DECIDE_EXEC = 3'b100, 
              CORRECT = 3'b101, CONVERT = 3'b110, DONE = 3'b111;
    reg [2:0] state;

    // Control Unit: Decizia bazata pe A[8:6]
    wire is_pos = (A[8:6] >= 3'b001 && A[8:6] <= 3'b011);
    wire is_neg = (A[8:6] >= 3'b100 && A[8:6] <= 3'b110);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            done <= 0;
        end else begin
            case (state)
                IDLE: begin
                    done <= 0;
                    if (start) state <= INIT;
                end

                INIT: begin
                    A <= 9'b0;
                    Q <= dividend;
                    Q_prime <= 8'b0;
                    M <= divisor;
                    count <= 0;
                    norm_count <= 0;
                    if (divisor == 0) state <= IDLE;
                    else state <= NORMALIZE;
                end

                NORMALIZE: begin
                    // Shiftarea pe toti bitii (A si Q ca un singur registru)
                    if (M[7] == 0) begin
                        M <= {M[6:0], 1'b0};
                        {A, Q} <= {A[7:0], Q, 1'b0}; 
                        norm_count <= norm_count + 1;
                    end else begin
                        state <= SHIFT;
                    end
                end

                SHIFT: begin
                    // Pasul 1 din bucla: Shift la stanga A si Q (bitul din Q7 trece in A0)
                    A <= {A[7:0], Q[7]};
                    Q <= {Q[6:0], 1'b0};
                    Q_prime <= {Q_prime[6:0], 1'b0};
                    state <= DECIDE_EXEC;
                end

                DECIDE_EXEC: begin
                    // Pasul 2 din bucla: Adunare/Scadere si inregistrare biti cat
                    if (is_pos) begin
                        A <= A - {M[7], M};
                        Q[0] <= 1;
                    end else if (is_neg) begin
                        A <= A + {M[7], M};
                        Q_prime[0] <= 1;
                    end
                    
                    if (count == 7) state <= CORRECT;
                    else begin
                        count <= count + 1;
                        state <= SHIFT;
                    end
                end

                CORRECT: begin
                    // Daca restul e negativ (A[8]=1), il restauram
                    if (A[8]) begin
                        A <= A + {M[7], M};
                    end
                    state <= CONVERT;
                end

                CONVERT: begin
                    // CORECTIA CRITICA: Daca A a fost negativ, scadem 1 din cat
                    // Folosim valoarea lui A inainte de corectia din starea anterioara 
                    // sau verificam daca restul curent are nevoie de ajustare fata de Q
                    if (dividend < ( (Q - Q_prime) * divisor )) begin
                        Q_final <= (Q - Q_prime) - 1'b1;
                    end else begin
                        Q_final <= Q - Q_prime;
                    end
                    
                    R_final <= A[7:0] >> norm_count;
                    done <= 1;
                    state <= DONE;
                end

                DONE: begin
                    done <= 0;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
