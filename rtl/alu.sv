module alu (
input  logic [3:0] a,
    input  logic [3:0] b,
    input  logic [1:0] op, 
    output logic [3:0] y,
    output logic       zf,   
    output logic       nf,  
    output logic       cf,   
    output logic       vf
);

logic [4:0] temp_sum;
logic [3:0] b_sub;
logic [4:0] temp_sub;

always_comb begin
    y = 4'b000;
    cf = 1'b0;
    vf = 1'b0;
    temp_sum = 5'b0000;
    b_sub = ~b;
    temp_sub = 5'b0000;

    case (op)
        2'b00: begin // ADD a + b
            temp_sum = {1'b0, a} + {1'b0, b};
            y = temp_sum[3:0];
            cf = temp_sum[4];
            vf = (~a[3] & ~b[3] & y[3]) | (a[3] & b[3] & ~y[3]);
        end
        2'b01: begin // SUB: a - b = a + (~b) + 1
                temp_sub = {1'b0, a} + {1'b0, b_sub} + 5'b00001;
                y        = temp_sub[3:0];
                cf       = temp_sub[4]; // 1 = no borrow, 0 = borrow
                vf       = (~a[3] & ~b_sub[3] & y[3]) | (a[3] & b_sub[3] & ~y[3]);
            end
            2'b10: begin // AND
                y = a & b;
            end
            2'b11: begin // OR
                y = a | b;
            end
            default: begin
                y = 4'b0000;
            end
        endcase


        zf = (y == 4'b0000);
        nf = y[3];
    end
    endmodule
