module sort2 (
    input logic [3:0] a,
    input logic [3:0] b,
    output logic [3:0] lo,
    output logic [3:0] hi,
    output logic      swap
);

always_comb begin
    lo = a;
    hi = b;
    swap = 1'b0;

            if ($signed(a) > $signed(b)) begin
                swap = 1'b1;
                lo = b;
                hi = a;
            end
            else begin
                swap = 1'b0;
            end
        end
endmodule
