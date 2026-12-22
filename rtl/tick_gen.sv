module tick_gen #(
    parameter int COUNT_MAX = 9
) (
    input logic clk,
    input logic rst,
    output logic tick
);

    localparam int Width = (COUNT_MAX <= 0) ? 1 : $clog2(COUNT_MAX + 1);
    localparam logic [Width-1:0] MAX_VAL = COUNT_MAX; 
    
    logic [Width-1:0] count;

    assign tick = (count == MAX_VAL);

    always_ff @(posedge clk) begin
        if (rst) begin
            count <= '0;
        end else if (count == MAX_VAL) begin
            count <= '0;
        end else begin
            count <= count + 1'b1;
        end
    end

endmodule