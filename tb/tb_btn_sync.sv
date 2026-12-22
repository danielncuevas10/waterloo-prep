module tb_btn_sync;

logic clk = 1'b0;
logic rst;
logic btn_raw;
logic clean_btn_out;

btn_sync dut (
    .clk(clk),
    .rst(rst),
    .btn_raw(btn_raw),
    .clean_btn_out(clean_btn_out)
);

always  #5 clk = ~clk;
int errors = 0;

    task automatic step;
    @(posedge clk);
    #1;
    endtask

    task automatic check_btn (input logic got, input logic exp);
        if (got !== exp) begin
            errors++;
            $display("FAIL: got=%b exp=%b", got, exp);
        end
    endtask

    initial begin 
        $dumpfile("build/tb_btn_sync.vcd");
        $dumpvars(0, tb_btn_sync);

        rst = 1'b1;
        btn_raw = 1'b0;
        step();
        rst = 1'b0;

        check_btn(clean_btn_out, 1'b0);
        btn_raw = 1'b1;
        step();
        check_btn(clean_btn_out, 1'b0);

        step();
        check_btn(clean_btn_out, 1'b1);
        btn_raw = 1'b0;
        step();
        check_btn(clean_btn_out, 1'b1);

        step();
        check_btn(clean_btn_out, 1'b0);



            if (errors == 0) begin
                $display("PASS");
            end else begin
                $display("FAILED: %0d errors", errors);
            end

    $finish;
  end

endmodule