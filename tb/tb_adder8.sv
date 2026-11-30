`timescale 1ns/1ps

module tb_adder8;
logic [7:0] a, b;
logic cin;
logic [7:0] sum;
logic cout;
logic [8:0] expected;
int errors = 0;
int count = 0;

adder8 dut (
    .a(a),
    .b(b),
    .cin(cin),
    .sum(sum),
    .cout(cout)
);

initial begin
    for (int i = 0; i < 256; i++) begin
        for (int j = 0; j < 256; j++) begin
            for (int k = 0; k < 2; k++) begin
                a = i;
                b = j;
                cin = k;
                #1;

                expected = i + j + k;
                count = count + 1;

                if ({cout, sum} !== expected) begin
                    errors = errors + 1;
                    if (errors <= 10) begin
                        $display("Fail a=%0d b=%0d cin=%0d: got=%b exp=%b",
                        a, b, cin, {cout, sum}, expected);
                    end
                end
            end
        end
    end

    $display("Checked %0d vectors", count);
        if (errors == 0)
            $display("PASS");
        else
            $display("FAILED: %0d errors", errors);

        $finish;

end
endmodule