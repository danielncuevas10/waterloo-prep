`timescale 1ns/1ps

module tb_half_adder;
    logic a, b, s, c;
    integer errors = 0;

    half_adder dut (
        .a(a),
        .b(b),
        .s(s),
        .c(c)
    );

    task check(input logic got, input logic exp, input string name);
        begin
            if (got !== exp) begin
                $display("FAIL %s: got=%b exp=%b", name, got, exp);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("build/tb_half_adder.vcd");
        $dumpvars(0, tb_half_adder);

        a = 1'b0; b = 1'b0; #1;
        check(s, 1'b0, "a0_b0_s");
        check(c, 1'b0, "a0_b0_c");

        a = 1'b0; b = 1'b1; #1;
        check(s, 1'b1, "a0_b1_s");
        check(c, 1'b0, "a0_b1_c");

        a = 1'b1; b = 1'b0; #1;
        check(s, 1'b1, "a1_b0_s");
        check(c, 1'b0, "a1_b0_c");

        a = 1'b1; b = 1'b1; #1;
        check(s, 1'b0, "a1_b1_s");
        check(c, 1'b1, "a1_b1_c");

        if (errors == 0)
            $display("PASS");
        else
            $display("FAIL (%0d errors)", errors);

        $finish;
    end
endmodule