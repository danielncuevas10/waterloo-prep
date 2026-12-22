module btn_sync (
    input logic clk,
    input logic rst,
    input logic btn_raw,
    output logic clean_btn_out
);

    logic button_catcher;
    logic clean_btn;

    always_ff @(posedge clk) begin
        if(rst) begin
            button_catcher <= 1'b0;
            clean_btn <= 1'b0;
        end else begin
            button_catcher <= btn_raw;
            clean_btn <= button_catcher;
        end
    end

    assign clean_btn_out = clean_btn;

endmodule