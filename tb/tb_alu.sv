`timescale 1ns/1ps

module tb_alu;
    logic [3:0] a;
    logic [3:0] b;
    logic [1:0] op;
    logic [3:0] y;
    logic       zf, nf, cf, vf;

    alu dut (
        .a(a),
        .b(b),
        .op(op),
        .y(y),
        .zf(zf),
        .nf(nf),
        .cf(cf),
        .vf(vf)
    );


    task automatic check_case(
        input logic [3:0] ta,
        input logic [3:0] tb,
        input logic [1:0] top,
        input logic [7:0] expected_bundle
    );
        logic [7:0] actual_bundle;
        begin
            a = ta;
            b = tb;
            op = top;
            #10;
            actual_bundle = {y, zf, nf, cf, vf};
            if (actual_bundle === expected_bundle) begin
                $display("PASS: op=%b a=%b b=%b -> y=%b z=%b n=%b c=%b v=%b",
                         op, a, b, y, zf, nf, cf, vf);
            end else begin
                $display("FAIL: op=%b a=%b b=%b -> got {y,z,n,c,v}=%b, expected %b",
                         op, a, b, actual_bundle, expected_bundle);
            end
        end
    endtask

    initial begin
        // 1. ADD: 4'b0111 + 4'b0001 -> y=4'b1000, z=0, n=1, c=0, v=1
        check_case(4'b0111, 4'b0001, 2'b00, 8'b1000_0101);

        // 2. SUB: 4'b0101 - 4'b0011 -> y=4'b0010, z=0, n=0, c=1, v=0
        check_case(4'b0101, 4'b0011, 2'b01, 8'b0010_0010);

        // 3. SUB with borrow: 4'b0011 - 4'b0101 -> y=4'b1110, z=0, n=1, c=0, v=0
        check_case(4'b0011, 4'b0101, 2'b01, 8'b1110_0100);

        // 4. AND: 4'b1100 & 4'b1010 -> y=4'b1000, z=0, n=1, c=0, v=0
        check_case(4'b1100, 4'b1010, 2'b10, 8'b1000_0100);

        $finish;
    end
endmodule