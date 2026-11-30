`timescale 1ns/1ps

module tb_shifter;
  logic [7:0] din;
  logic [2:0] amt;
  logic [1:0] mode;
  logic [7:0] dout;
  int errors = 0;

  shifter dut (
    .din(din),
    .amt(amt),
    .mode(mode),
    .dout(dout)
  );

  task check(input logic [7:0] got, input logic [7:0] exp, input string name);
    begin
      if (got !== exp) begin
        $display("FAIL %s: got=%h exp=%h", name, got, exp);
        errors = errors + 1;
      end
    end
  endtask

  initial begin

    din = 8'hA5; amt = 3'd0; mode = 2'b00; #1; check(dout, 8'hA5, "left_0");
    din = 8'hA5; amt = 3'd1; mode = 2'b00; #1; check(dout, 8'h4A, "left_1");
    din = 8'hA5; amt = 3'd2; mode = 2'b00; #1; check(dout, 8'h94, "left_2");
    din = 8'hA5; amt = 3'd3; mode = 2'b00; #1; check(dout, 8'h28, "left_3");
    din = 8'hA5; amt = 3'd4; mode = 2'b00; #1; check(dout, 8'h50, "left_4");
    din = 8'hA5; amt = 3'd5; mode = 2'b00; #1; check(dout, 8'hA0, "left_5");
    din = 8'hA5; amt = 3'd6; mode = 2'b00; #1; check(dout, 8'h40, "left_6");
    din = 8'hA5; amt = 3'd7; mode = 2'b00; #1; check(dout, 8'h80, "left_7");

    din = 8'hA5; amt = 3'd0; mode = 2'b01; #1; check(dout, 8'hA5, "lshr_0");
    din = 8'hA5; amt = 3'd1; mode = 2'b01; #1; check(dout, 8'h52, "lshr_1");
    din = 8'hA5; amt = 3'd2; mode = 2'b01; #1; check(dout, 8'h29, "lshr_2");
    din = 8'hA5; amt = 3'd3; mode = 2'b01; #1; check(dout, 8'h14, "lshr_3");
    din = 8'hA5; amt = 3'd4; mode = 2'b01; #1; check(dout, 8'h0A, "lshr_4");
    din = 8'hA5; amt = 3'd5; mode = 2'b01; #1; check(dout, 8'h05, "lshr_5");
    din = 8'hA5; amt = 3'd6; mode = 2'b01; #1; check(dout, 8'h02, "lshr_6");
    din = 8'hA5; amt = 3'd7; mode = 2'b01; #1; check(dout, 8'h01, "lshr_7");

    din = 8'hA5; amt = 3'd0; mode = 2'b10; #1; check(dout, 8'hA5, "ashr_0");
    din = 8'hA5; amt = 3'd1; mode = 2'b10; #1; check(dout, 8'hD2, "ashr_1");
    din = 8'hA5; amt = 3'd2; mode = 2'b10; #1; check(dout, 8'hE9, "ashr_2");
    din = 8'hA5; amt = 3'd3; mode = 2'b10; #1; check(dout, 8'hF4, "ashr_3");
    din = 8'hA5; amt = 3'd4; mode = 2'b10; #1; check(dout, 8'hFA, "ashr_4");
    din = 8'hA5; amt = 3'd5; mode = 2'b10; #1; check(dout, 8'hFD, "ashr_5");
    din = 8'hA5; amt = 3'd6; mode = 2'b10; #1; check(dout, 8'hFE, "ashr_6");
    din = 8'hA5; amt = 3'd7; mode = 2'b10; #1; check(dout, 8'hFF, "ashr_7");

    din = 8'h80; amt = 3'd1; mode = 2'b10; #1; check(dout, 8'hC0, "ashr_80_1");
    din = 8'h80; amt = 3'd3; mode = 2'b10; #1; check(dout, 8'hF0, "ashr_80_3");
    din = 8'hFF; amt = 3'd1; mode = 2'b10; #1; check(dout, 8'hFF, "ashr_FF_1");
    din = 8'hFF; amt = 3'd2; mode = 2'b10; #1; check(dout, 8'hFF, "ashr_FF_2");

    din = 8'h03; amt = 3'd2; mode = 2'b11; #1; check(dout, 8'h0C, "mode11_03_2");
    din = 8'h15; amt = 3'd3; mode = 2'b11; #1; check(dout, 8'hA8, "mode11_15_3");

    if (errors == 0)
      $display("PASS");
    else
      $display("FAIL (%0d errors)", errors);

    $finish;
  end
endmodule