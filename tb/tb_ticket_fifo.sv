module tb_ticket_fifo;

  localparam int SLOTS  = 4;
  localparam int ITEM_W = 8;

  logic              clk = 1'b0;
  logic              rst;
  logic              put_en;
  logic              take_en;
  logic [ITEM_W-1:0] ticket_in;
  logic [ITEM_W-1:0] ticket_out;
  logic              shelf_full;
  logic              shelf_empty;

  int errors = 0;

  ticket_fifo #(
    .SLOTS (SLOTS),
    .ITEM_W(ITEM_W)
  ) dut (
    .clk        (clk),
    .rst        (rst),
    .put_en     (put_en),
    .take_en    (take_en),
    .ticket_in  (ticket_in),
    .ticket_out (ticket_out),
    .shelf_full (shelf_full),
    .shelf_empty(shelf_empty)
  );

  always #5 clk = ~clk;

  // Property check run after EVERY clock tick: rules that must NEVER break
  task automatic check_rules();
    if (shelf_full && shelf_empty) begin
      errors++;
      $display("FAIL @%0t: shelf_full and shelf_empty both 1!", $time);
    end
    if (dut.stored_count > SLOTS) begin
      errors++;
      $display("FAIL @%0t: stored_count (%0d) exceeded SLOTS!", $time, dut.stored_count);
    end
  endtask

  task automatic step();
    @(posedge clk);
    #1;
    check_rules();
  endtask

  task automatic check_bit(input string name, input logic got, input logic exp);
    if (got !== exp) begin
      errors++;
      $display("FAIL @%0t %s: got=%b exp=%b", $time, name, got, exp);
    end
  endtask

  task automatic check_val(input string name, input logic [ITEM_W-1:0] got, input logic [ITEM_W-1:0] exp);
    if (got !== exp) begin
      errors++;
      $display("FAIL @%0t %s: got=%h exp=%h", $time, name, got, exp);
    end
  endtask

  initial begin
    $dumpfile("build/tb_ticket_fifo.vcd");
    $dumpvars(0, tb_ticket_fifo);

    // 1. Reset: rack starts empty
    rst = 1'b1; put_en = 1'b0; take_en = 1'b0; ticket_in = '0;
    step();
    rst = 1'b0;
    check_bit("empty after rst", shelf_empty, 1'b1);
    check_bit("full after rst",  shelf_full,  1'b0);

    // 2. Cashier places 4 orders: A1, B2, C3, D4
    put_en = 1'b1;
    ticket_in = 8'hA1; step();
    ticket_in = 8'hB2; step();
    ticket_in = 8'hC3; step();
    ticket_in = 8'hD4; step();
    put_en = 1'b0;
    check_bit("full after 4 puts", shelf_full, 1'b1);

    // 3. Cashier tries a 5th order while full (8'hEE) -> must be ignored!
    put_en = 1'b1; ticket_in = 8'hEE; step();
    put_en = 1'b0;
    check_bit("still full", shelf_full, 1'b1);
    check_val("oldest still A1", ticket_out, 8'hA1);

    // 4. Barista takes all 4 orders -> must come out A1, B2, C3, D4
    check_val("read 1", ticket_out, 8'hA1);
    take_en = 1'b1; step();
    check_val("read 2", ticket_out, 8'hB2);
    step();
    check_val("read 3", ticket_out, 8'hC3);
    step();
    check_val("read 4", ticket_out, 8'hD4);
    step();
    take_en = 1'b0;
    check_bit("empty after 4 takes", shelf_empty, 1'b1);

    // 5. Simultaneous put + take (put 8'h11, then put 8'h22 while taking 8'h11)
    put_en = 1'b1; ticket_in = 8'h11; step(); // count = 1, ticket_out = 11
    put_en = 1'b1; take_en = 1'b1; ticket_in = 8'h22; step(); // count stays 1!
    put_en = 1'b0; take_en = 1'b0;
    check_val("after simul op, oldest is 22", ticket_out, 8'h22);
    check_bit("not empty", shelf_empty, 1'b0);

    if (errors == 0) $display("PASS");
    else             $display("FAILED: %0d errors", errors);

    $finish;
  end

endmodule