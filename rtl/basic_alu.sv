module basic_alu (
    input  logic [1:0] a,
    input  logic [1:0] b,
    input  logic [1:0] op,
    output logic [1:0] y,
    output logic       zf,
    output logic       nf,
    output logic       cf,
    output logic       vf
);
    logic [2:0] sum;
    logic [2:0] sub;

    always_comb begin
        y   = 2'b00;
        cf  = 1'b0;
        vf  = 1'b0;
        sum = 3'b000;
        sub = 3'b000;

        case (op)
            2'b00: begin // ADD
                sum = {1'b0, a} + {1'b0, b};
                y   = sum[1:0];
                cf  = sum[2];
                vf  = (~a[1] & ~b[1] & y[1]) | (a[1] & b[1] & ~y[1]);
            end
            2'b01: begin // SUB
                sub = {1'b0, a} + {1'b0, ~b} + 3'b001;
                y   = sub[1:0];
                cf  = sub[2];
                vf  = (~a[1] & b[1] & y[1]) | (a[1] & ~b[1] & ~y[1]);
            end
            2'b10: begin // AND
                y = a & b;
            end
            default: begin
                y = 2'b00;
            end
        endcase

        zf = (y == 2'b00);
        nf = y[1];
    end
endmodule
