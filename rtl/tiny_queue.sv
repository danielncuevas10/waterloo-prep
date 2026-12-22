module tiny_queue (
    input logic         clk,
    input logic         rst,
    input logic         push,
    input logic         pop,
    input logic [7:0]   din,
    output logic [7:0]  dout,
    output logic        empty,
    output logic        full
);

logic [1:0]  count;
logic [7:0]  mem [0:1];
logic        write_slot;
logic        read_slot;

logic do_push;
logic do_pop;

assign do_push = push && !full;
assign do_pop  = pop  && !empty;

    always_ff @(posedge clk) begin
        if (rst) begin
            write_slot <= 1'b0;     // Next write starts at slot 0
            read_slot <= 1'b0;      // Next read starts at slot 0
            count <= 2'b0;          // Queue starts emtpy
        end else if (do_push) begin
            mem[write_slot] <= din;             // Stores din into whichever slot (0 or 1) write_slot points to
            write_slot      <= ~write_slot;     // Flips 0 -> 1 so the next push goes to another slot
            count           <= count + 2'b1;    // Increases stored item count +1
        end else if (do_pop) begin
            read_slot       <= ~read_slot;      
            count           <= count - 2'd1;
        end

    end
    assign dout = mem[read_slot];
    assign empty = (count == 2'd0);
    assign full  = (count == 2'd2);

endmodule