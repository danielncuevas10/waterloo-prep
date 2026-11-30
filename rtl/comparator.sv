module comparator (
    input logic [7:0] a,
    input logic [7:0] b,
    output logic eq,
    output logic lt,
    output logic gt
);

    always_comb begin
        eq = 1'b0;
        lt = 1'b0;
        gt = 1'b0;
        if ( a == b)
            eq = 1'b1;
        else if ( a < b)
            lt = 1'b1;
        else 
            gt = 1'b1;
    end
endmodule