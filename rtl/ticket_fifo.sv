module ticket_fifo #(
    parameter int SLOTS = 4,
    parameter int ITEM_W = 8
) (
    input logic clk,                        //Cafe clock
    input logic rst,                        //Reset, clears the rack
    input logic put_en,                     //Cashier wants to add a new ticket
    input logic take_en,                    //Barista wants to take the oldest ticket
    input logic [ITEM_W-1:0] ticket_in,     //New order ticket from cashier
    output logic [ITEM_W-1:0] ticket_out,   //Oldest order ticket shown to barista
    output logic shelf_full,                //1 when ALL slots are busy
    output logic shelf_empty                //1 when ZERO tickets are on the rack
);

    localparam int SLOTS_BITS = $clog2(SLOTS); //4 slots = 2 bits: 00, 01, 10, 11

    logic [ITEM_W-1:0] rack [0:SLOTS-1];       //Physical order: SLOTS cubbies, each ITEM_W bits wide

    logic [SLOTS_BITS-1:0] write_slot;         //Which cubby the cashier puts the NEXT ticket into
    logic [SLOTS_BITS-1:0] read_slot;          //Which cubby the barista takes the OLDEST ticket from
    logic [SLOTS_BITS:0] stored_count;         //How many tickets are on the rack

    //Signals: only allow a put if not full, and only allow a take if not empty
    logic can_put;
    logic can_take;

    assign shelf_full = (stored_count == SLOTS);
    assign shelf_empty = (stored_count == 0);

    assign can_put  = put_en  && !shelf_full;
    assign can_take = take_en && !shelf_empty;

    assign ticket_out = rack[read_slot];

    always_ff @(posedge clk) begin
        if (rst) begin
            //Opening, empty rack
            write_slot      <= '0;
            read_slot       <= '0;
            stored_count    <= '0;
        end else begin
            if (can_put) begin
                //Putting a ticket in cubby write_slot and moving to the next cubby
                rack[write_slot] <= ticket_in;
                write_slot       <= (write_slot == SLOTS - 1) ? '0 : write_slot + 1'b1;
            end

            //Barista finishes the oldest ticket and moves read_slot to the next cubby
            if (can_take) begin
                read_slot <= (read_slot == SLOTS - 1) ? '0 : read_slot + 1'b1;
            end

            //Update the total tickets on the rack
            if (can_put && !can_take) begin
                stored_count <= stored_count + 1'b1; // +1 ticket
            end else if (can_take && !can_put) begin
                stored_count <= stored_count - 1'b1; // -1 ticket
            end
        end
    end

    endmodule
