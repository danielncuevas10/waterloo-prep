`timescale 1ns/1ps

module tb_comparator;

    logic [7:0] a;
    logic [7:0] b;

    logic eq;
    logic lt;
    logic gt;

    int errors = 0;

    comparator dut (
        .a(a),
        .b(b),
        .eq(eq),
        .lt(lt),
        .gt(gt)
    );

    task check(input logic got, input logic exp, input string name);
        begin
            if (got !== exp) begin
                $display("FAIL %s: got=%b exp=%b", name, got, exp);

                errors = errors + 1;
            end
        end
    endtask

task check_onehot(input logic e, input logic l, input logic g, input string name);
    begin
      if ((e + l + g) !== 1) begin

        $display("FAIL %s: not one-hot (eq=%b lt=%b gt=%b)", name, e, l, g);

        errors = errors + 1;
      end
    end
  endtask

  task apply_case(
    input logic [7:0] ta,
    input logic [7:0] tb,
    input logic exp_eq,
    input logic exp_lt,
    input logic exp_gt,
    input string label
  );

    begin
      a = ta;
      b = tb;
  
      #1;
     
      check(eq, exp_eq, {label, "_eq"});
      
      check(lt, exp_lt, {label, "_lt"});
     
      check(gt, exp_gt, {label, "_gt"});
     
      check_onehot(eq, lt, gt, label);

    end
  endtask

  initial begin


    apply_case(8'h00, 8'h00, 1'b1, 1'b0, 1'b0, "row1_00_00");

    apply_case(8'h00, 8'hFF, 1'b0, 1'b1, 1'b0, "row2_00_FF");

    apply_case(8'hFF, 8'h00, 1'b0, 1'b0, 1'b1, "row3_FF_00");

    apply_case(8'hFF, 8'hFF, 1'b1, 1'b0, 1'b0, "row4_FF_FF");

    apply_case(8'h7F, 8'h80, 1'b0, 1'b1, 1'b0, "row5_7F_80");
  
    apply_case(8'h80, 8'h7F, 1'b0, 1'b0, 1'b1, "row6_80_7F");

    apply_case(8'h01, 8'h02, 1'b0, 1'b1, 1'b0, "row7_01_02");

    apply_case(8'h42, 8'h42, 1'b1, 1'b0, 1'b0, "row8_42_42");

    apply_case(8'h80, 8'h80, 1'b1, 1'b0, 1'b0, "row9_80_80");

    if (errors == 0)
      $display("PASS");

    else


    $finish;
  end

endmodule
