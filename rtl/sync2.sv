module sync2 (
    input logic clk,
    input logic rst,
    input logic async_in,
    output logic sync_out
);

logic f1;
logic f2;

    always_ff @(posedge clk) begin
        if (rst) begin
            f1 <= 1'b0;
            f2 <= 1'b0;
        end
        else begin
            f1 <= async_in;
            f2 <= f1;
        end

    end

    assign sync_out = f2;
endmodule