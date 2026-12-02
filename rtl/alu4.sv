module alu4 (
    input logic [3:0] a,
    input logic [3:0] b,
    input logic [2:0] op,
    output logic [3:0] y,
    output logic zf, nf, cf, vf
);

    logic [4:0] sum;
    logic [4:0] sub;

always_comb begin
    y = 4'b0000;
    cf = 1'b0;
    vf = 1'b0;
    sum = 5'd0;
    sub = 5'd0;

        case (op)
            3'b000: begin
                sum = {1'b0, a} + {1'b0, b};
                y = sum[3:0];
                cf = sum[4];
                vf  = (~a[3] & ~b[3] & y[3]) | (a[3] & b[3] & ~y[3]);
            end
            3'b001: begin
                sub = {1'b0, a} + {1'b0, ~b} + 5'd1;
                y = sub[3:0];
                cf = sub[4];
                vf  = (a[3] & ~b[3] & ~y[3]) | (~a[3] & b[3] & y[3]);
            end
            3'b010: begin
                y = a & b;
            end
            3'b011: begin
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


