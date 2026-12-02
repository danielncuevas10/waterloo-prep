`timescale 1ns/1ps

module tb_basic_alu;
    logic [1:0] a;
    logic [1:0] b;
    logic [1:0] op;
    logic [1:0] y;
    logic       zf, nf, cf, vf;

    basic_alu dut (
        .a(a),
        .b(b),
        .op(op),
        .y(y),
        .zf(zf),
        .nf(nf),
        .cf(cf),
        .vf(vf)
    );

    task automatic run_test(
        input logic [1:0] ta,
        input logic [1:0] tb,
        input logic [1:0] top,
        input logic [5:0] exp 
    );
        logic [5:0] got;
        begin
            a = ta;
            b = tb;
            op = top;
            #10;
            got = {y, zf, nf, cf, vf};
            if (got === exp) begin
                $display("PASS: op=%b a=%b b=%b -> y=%b z=%b n=%b c=%b v=%b",
                         op, a, b, y, zf, nf, cf, vf);
            end else begin
                $display("FAIL: op=%b a=%b b=%b -> got=%b exp=%b",
                         op, a, b, got, exp);
            end
        end
    endtask

    initial begin

        run_test(2'b01, 2'b01, 2'b00, 6'b10_0101);

        run_test(2'b11, 2'b11, 2'b01, 6'b00_1010);

        run_test(2'b11, 2'b10, 2'b10, 6'b10_0100);

        $finish;
    end
endmodule