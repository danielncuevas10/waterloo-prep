`timescale 1ns/1ps

// Signals
module tb_sort2;
    logic [3:0] a;
    logic [3:0] b;
    logic [3:0] lo;
    logic [3:0] hi;
    logic       swap;

    int checked = 0;
    int errors  = 0;

// Connection to every port
    sort2 dut (
        .a    (a),
        .b    (b),
        .lo   (lo),
        .hi   (hi),
        .swap (swap)
    );

//Errors, counts and checks
    task automatic check_directed(
        input int         idx,
        input logic [3:0] ta,
        input logic [3:0] tb_val,
        input logic [3:0] exp_lo,
        input logic [3:0] exp_hi,
        input logic       exp_swap
    );
        a = ta;
        b = tb_val;
        #1;
        if (lo !== exp_lo || hi !== exp_hi || swap !== exp_swap) begin
            errors++;
            if (errors <= 10) begin
                $display("FAIL DIR #%0d: a=%0h b=%0h -> got (lo=%0h, hi=%0h, swap=%0b), exp (lo=%0h, hi=%0h, swap=%0b)",
                         idx, a, b, lo, hi, swap, exp_lo, exp_hi, exp_swap);
            end
        end
    endtask

    initial begin
        // 1. Directed checks (#1 - #9)
        // One check per row
        check_directed(1, 4'h3, 4'h5, 4'h3, 4'h5, 1'b0);
        check_directed(2, 4'h5, 4'h3, 4'h3, 4'h5, 1'b1);
        check_directed(3, 4'h6, 4'h6, 4'h6, 4'h6, 1'b0);
        check_directed(4, 4'hF, 4'h1, 4'hF, 4'h1, 1'b0);
        check_directed(5, 4'h1, 4'hF, 4'hF, 4'h1, 1'b1);
        check_directed(6, 4'h8, 4'h7, 4'h8, 4'h7, 1'b0);
        check_directed(7, 4'h7, 4'h8, 4'h8, 4'h7, 1'b1);
        check_directed(8, 4'h8, 4'h8, 4'h8, 4'h8, 1'b0);
        check_directed(9, 4'hE, 4'hB, 4'hB, 4'hE, 1'b1);

        // 2. 256-pair 
        // Nested ifs and waiting #1
        for (int ia = 0; ia < 16; ia++) begin
            for (int ib = 0; ib < 16; ib++) begin
                a = ia[3:0];
                b = ib[3:0];
                #1;
                checked++;

                // P1: lo <= hi (signed)
                if (!($signed(lo) <= $signed(hi))) begin
                    errors++;
                    if (errors <= 10)
                        $display("FAIL P1: a=%0h b=%0h lo=%0h hi=%0h", a, b, lo, hi);
                end

                // P2: outputs match inputs in order indicated by swap
                if (swap === 1'b0) begin
                    if (lo !== a || hi !== b) begin
                        errors++;
                        if (errors <= 10)
                            $display("FAIL P2 (swap=0): a=%0h b=%0h lo=%0h hi=%0h", a, b, lo, hi);
                    end
                end else if (swap === 1'b1) begin
                    if (lo !== b || hi !== a) begin
                        errors++;
                        if (errors <= 10)
                            $display("FAIL P2 (swap=1): a=%0h b=%0h lo=%0h hi=%0h", a, b, lo, hi);
                    end
                end else begin
                    errors++;
                    if (errors <= 10)
                        $display("FAIL P2 (swap X/Z): a=%0h b=%0h swap=%0b", a, b, swap);
                end

                // P3: when a == b, swap must be 0
                if (a === b && swap !== 1'b0) begin
                    errors++;
                    if (errors <= 10)
                        $display("FAIL P3 (a==b): a=%0h b=%0h swap=%0b", a, b, swap);
                end
            end
        end

        //Print Pass or Fail
        if (checked == 0 || errors != 0)
            $display("FAILED: %0d errors (checked %0d)", errors, checked);
        else
            $display("PASS: checked %0d pairs", checked);

        $finish;
    end
endmodule