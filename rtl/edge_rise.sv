module edge_rise (
    input logic clk,
    input logic rst,
    input logic sig_in,
    output logic pulse_out
);

logic sig_prev;

always_ff @(posedge clk) begin
        if (rst) begin
            sig_prev <= 1'b0;
        end else begin
            sig_prev <= sig_in;
        end
    end
assign pulse_out = (~rst) & sig_in & (~sig_prev);

endmodule


