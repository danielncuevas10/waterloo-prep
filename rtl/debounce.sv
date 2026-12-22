module debounce #(
    parameter int STABLE_CYCLES = 4
) (
    input logic clk,
    input logic rst,
    input logic noisy_in,
    output logic pulse,
    output logic clean_out
);

    localparam int COUNT_WIDTH = (STABLE_CYCLES <= 1) ? 1 : $clog2(STABLE_CYCLES + 1);


    logic sync_ff1, sync_ff2;
    logic stable_q;
    logic [COUNT_WIDTH-1:0] steady_cycles;
    logic clean_prev;

    always_ff @(posedge clk) begin
        if(rst) begin
            sync_ff1 <= '0;
            sync_ff2 <= '0;
        end else begin
            sync_ff1 <= noisy_in;
            sync_ff2 <= sync_ff1;
        end
    end
    
    always_ff @(posedge clk) begin
        if(rst) begin
            stable_q <= '0;
            steady_cycles <= '0;
        end else if (sync_ff2 == stable_q) begin
            steady_cycles <= '0;
        end else if (steady_cycles == COUNT_WIDTH'(STABLE_CYCLES - 1)) begin
            stable_q <= sync_ff2;
            steady_cycles <= '0;
        end else begin
            steady_cycles <= steady_cycles + 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if(rst) begin
            clean_prev <= '0;
        end else begin
            clean_prev <= stable_q;
        end
    end

        assign clean_out = stable_q;
        assign pulse = stable_q & ~clean_prev;

endmodule