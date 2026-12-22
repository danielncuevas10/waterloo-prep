module shift_compare (
    input logic clk,
    input logic din,
    output logic [3:0] nb,  // non-blocking
    output logic [3:0] bl   // blocking
);

    always_ff @(posedge clk) begin
        nb[0] <= din;
        nb[1] <= nb[0];
        nb[2] <= nb[1];
        nb[3] <= nb[2];
    end

    always_ff @(posedge clk) begin
        bl[0] = din;
        bl[1] = bl[0];
        bl[2] = bl[1];
        bl[3] = bl[2];
    end
    
endmodule
