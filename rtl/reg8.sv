module reg8 (
    input logic clk,
    input logic rst,
    input logic en,
    input logic [7:0] d,
    output logic [7:0] q
);

    always_ff @(posedge clk) begin
        if (rst) begin
            q <= 8'd0;
        end
        else if (en) begin
            q <= d;
        end
    end // No else at the end needed in an always_ff, so the flip-flops hold their current value


endmodule