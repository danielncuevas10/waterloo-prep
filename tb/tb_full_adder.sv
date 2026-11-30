`timescale 1ns/1ps

module tb_full_adder;

    logic a, b, cin;
    logic s, c;
    integer errors = 0;

    full_adder dut (
        .a(a),
        .b(b),
        .cin(cin),
        .s(s),
        .c(c)
    );

    task check (input logic exp, input logic got, input string name);
     begin
        if ( exp !== got ) begin
            $display("Fail: %s: got=%b, exp=%b", name, exp, got);
            errors = errors + 1;
        end
     end
    endtask

    initial begin
        $dumpfile("build/tb_full_adder.vcd");
        $dumpvars(0, tb_full_adder);

a = 1'b0; b = 1'b0; cin = 1'b0; #1;
        check(1'b0, s, "r0_s");
        check(1'b0, c, "r0_c");

        a = 1'b0; b = 1'b0; cin = 1'b1; #1;
        check(1'b1, s, "r1_s");
        check(1'b0, c, "r1_c");

        a = 1'b0; b = 1'b1; cin = 1'b0; #1;
        check(1'b1, s, "r2_s");
        check(1'b0, c, "r2_c");

        a = 1'b0; b = 1'b1; cin = 1'b1; #1;
        check(1'b0, s, "r3_s");
        check(1'b1, c, "r3_c");

        a = 1'b1; b = 1'b0; cin = 1'b0; #1;
        check(1'b1, s, "r4_s");
        check(1'b0, c, "r4_c");

        a = 1'b1; b = 1'b0; cin = 1'b1; #1;
        check(1'b0, s, "r5_s");
        check(1'b1, c, "r5_c");

        a = 1'b1; b = 1'b1; cin = 1'b0; #1;
        check(1'b0, s, "r6_s");
        check(1'b1, c, "r6_c");

        a = 1'b1; b = 1'b1; cin = 1'b1; #1;
        check(1'b1, s, "r7_s");
        check(1'b1, c, "r7_c");

        if(errors == 0)
            $display("Pass");
        else 
            $display( "Fail  (%0d errors)", errors);
        
        $finish;

    end

endmodule



