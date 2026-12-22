`timescale 1ns/1ps

module tb_shift_compare;
  logic       clk = 1'b0;
  logic       din;
  logic [3:0] nb;
  logic [3:0] bl;
  int         cyc = 0;

  always #5 clk = ~clk;

  task automatic step;
    @(posedge clk);
    #1;
  endtask

  shift_compare dut (
    .clk(clk),
    .din(din),
    .nb(nb),
    .bl(bl)
  );

  task automatic show_edge;
    step();
    cyc++;
    $display("%3d |  %b  |     %b      |    %b", cyc, din, nb, bl);
  endtask

  initial begin
    $dumpfile("build/tb_shift_compare.vcd");
    $dumpvars(0, tb_shift_compare);

    // Clear initial x's with din = 0 before starting the 5-edge pulse test
    din = 1'b0;
    step();
    cyc = 0;

    $display("clk | din | non-blocking | blocking");
    $display("----+-----+--------------+---------");

    // Edge 1: pulse din = 1 for one clock edge
    din = 1'b1;
    show_edge();

    // Edges 2..5: return din to 0 and step four more times
    din = 1'b0;
    show_edge();
    show_edge();
    show_edge();
    show_edge();

    $finish;
  end
endmodule