module tb_dff;

logic rst;
logic d;
logic q;
logic clk = 0;

    dff dut (
        .rst(rst),
        .clk(clk),
        .d(d),
        .q(q)
    );

    task automatic step;
    @(posedge clk);
    #1;
  endtask

    always #5 clk = ~clk;
    int errors = 0;

    task automatic check_bit( input logic got, input logic exp);
        if(got !== exp) begin
            errors++;
            $display("Error: got=%b exp=%b", got, exp);
        end
    endtask
    

    initial begin
        rst = 1'b0;
        d = 1'b0;

        // Row 01
        rst = 1'b1;
        d = 1'b0;
        step();
        check_bit(q, 1'b0);

        // Row 2
        rst = 1'b1;
        d = 1'b1;
        step();
        check_bit(q, 1'b0);

        // Row 3
        rst = 1'b0;
        d = 1'b1;
        step();
        check_bit(q, 1'b1);

        // Row 4
        rst = 1'b0;
        d = 1'b0;
        step();
        check_bit(q, 1'b0);

        // Row 5
        rst = 1'b1;
        d = 1'b0;
        step();
        check_bit(q, 1'b0);

        if (errors == 0)
            $display("PASS");
        else 
            $display("Failed: %0d errors", errors);

        $finish;
    end
endmodule