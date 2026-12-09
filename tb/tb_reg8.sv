module tb_reg8;

logic clk = 1'b0;
logic rst;
logic en;
logic [7:0] d;
logic [7:0] q;

    reg8 dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .d(d),
        .q(q)
    );

    task automatic step;
    @(posedge clk);
    #1;
    endtask

    always #5 clk = ~clk;
    int errors = 0;

    task automatic check_vec ( input logic [7:0] got, input logic [7:0] exp);
        if ( got !== exp) begin
            errors++;
            $display("FAIL: got=%b exp=%b", got, exp);
        end
    endtask

    initial begin
        rst = 1'b0;
        en  = 1'b0;
        d   = 8'd0;

        //Row 1
        rst = 1'b1;
        en  = 1'b1;
        d   = 8'hAA;
        step();
        check_vec(q, 8'd0);

        //Row 2
        rst = 1'b0;
        en  = 1'b1;
        d   = 8'h3C;
        step();
        check_vec(q, 8'h3C);

        //Row 3
        rst = 1'b0;
        en  = 1'b0;
        d   = 8'hFF;
        step();
        check_vec(q, 8'h3C);

        //Row 4
        rst = 1'b0;
        en  = 1'b1;
        d   = 8'h12;
        step();
        check_vec(q, 8'h12);

        //Row 5
        rst = 1'b1;
        en  = 1'b0;
        d   = 8'h99;
        step();
        check_vec(q, 8'd0);

        if (errors == 0) begin
            $display("PASS");
        end
        else begin
            $display("FAIL: %0d", errors);
        end

        $finish;
    end
endmodule