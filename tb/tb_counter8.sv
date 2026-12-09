module tb_counter8;

logic clk = 1'b0;
logic rst;
logic en;
logic [7:0] count;

    counter8 dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .count(count)
    );

    task automatic step;
    @(posedge clk);
    #1;
    endtask

    always #5 clk = ~clk;
    int errors = 0;

    task automatic check_count (input logic [7:0] got, input logic [7:0] exp);
        if (got !== exp) begin
            errors++;
            $display("FAIL: got=%b exp=%b", got, exp);
        end
    endtask

    initial begin
        $dumpfile("build/tb_counter8.vcd");
        $dumpvars(0, tb_counter8);

        rst = 1'b0;
        en  = 1'b0;

        //Row 01
        rst = 1'b1;
        en  = 1'b1;
        step();
        check_count(count, 8'h00);

        //Row 2
        rst = 1'b0;
        en  = 1'b1;
        step();
        check_count(count, 8'h1);

        //Row 3
        rst = 1'b0;
        en  = 1'b1;
        step();
        check_count(count, 8'h2);

        //Row 4
        rst = 1'b0;
        en  = 1'b0;
        step();
        check_count(count, 8'h2);

        //Row 5
        rst = 1'b0;
        en  = 1'b1;
        step();
        check_count(count, 8'h3);

        if (errors == 0) begin
            $display("PASS");
        end
        else begin
            $display("FAIL: %0d", errors);
        end

        $finish;

    end
endmodule