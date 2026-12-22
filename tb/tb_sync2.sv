module tb_sync2;

logic clk = 1'b0;
logic rst;
logic async_in;
logic sync_out;

sync2 dut (
    .clk(clk),
    .rst(rst),
    .async_in(async_in),
    .sync_out(sync_out)
);

always #5 clk = ~clk;
int errors = 0;

    task automatic step;
    @(posedge clk);
    #1;
    endtask

    
    task automatic check_clk (input logic got, input logic exp);
        if (got !== exp) begin
            errors++;
            $display("FAIL: got=%b exp=%b", got, exp);
        end
    endtask

    initial begin
        $dumpfile("build/tb_sync2.vcd");
        $dumpvars(0, tb_sync2);

        rst = 1'b1;
        async_in = 1'b0;
        step();

        //Releasing reset
        rst = 1'b0;
        check_clk(sync_out, 1'b0);

        // 2
        async_in = 1'b1;
        step();
        check_clk(sync_out, 1'b0);

        //3
        async_in = 1'b0;
        step();
        check_clk(sync_out, 1'b1);

        step();
        check_clk(sync_out, 1'b0);


    if (errors == 0) begin
      $display("PASS");
    end else begin
      $display("FAILED: %0d errors", errors);
    end

    $finish;
  end

endmodule

