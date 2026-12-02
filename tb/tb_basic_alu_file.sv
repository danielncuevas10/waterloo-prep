`timescale 1ns/1ps

module tb_basic_alu_file;
    logic [1:0] a, b, op;
    logic [1:0] y;
    logic       zf, nf, cf, vf;

    logic [1:0] y_exp;
    logic [3:0] flags_exp;
    logic [5:0] got_vec, exp_vec;

    integer fd, total, errors, shown;

    basic_alu dut (
        .a(a), .b(b), .op(op),
        .y(y), .zf(zf), .nf(nf), .cf(cf), .vf(vf)
    );

    initial begin
        fd = $fopen("build/alu2_vectors.txt", "r");
        if (fd == 0) begin
            $display("FAILED: cannot open build/alu2_vectors.txt");
            $finish;
        end

        total  = 0;
        errors = 0;
        shown  = 0;

        while ($fscanf(fd, "%h %h %h %h %h\n", op, a, b, y_exp, flags_exp) == 5) begin
            #1;
            total   = total + 1;
            got_vec = {y, zf, nf, cf, vf};
            exp_vec = {y_exp, flags_exp};

            if (got_vec !== exp_vec) begin
                errors = errors + 1;
                if (shown < 10) begin
                    $display("MISMATCH #%0d: op=%0d a=%0d b=%0d got=%b exp=%b",
                             total, op, a, b, got_vec, exp_vec);
                    shown = shown + 1;
                end
            end
        end

        $fclose(fd);

        $display("checked %0d vectors", total);
        if (total == 0) begin
            $display("FAILED: 0 vectors read");
        end else if (errors == 0) begin
            $display("PASS");
        end else begin
            $display("FAILED: %0d errors", errors);
        end

        $finish;
    end
endmodule
