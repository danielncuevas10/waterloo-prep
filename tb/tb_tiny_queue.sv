module tb_tiny_queue;

    logic       clk = 1'b0;
    logic       rst;
    logic       push;
    logic       pop;
    logic [7:0] din;
    logic [7:0] dout;
    logic       empty;
    logic       full;

    int errors = 0;

    tiny_queue dut (
        .clk  (clk),
        .rst  (rst),
        .push (push),
        .pop  (pop),
        .din  (din),
        .dout (dout),
        .empty(empty),
        .full (full)
    );

    always #5 clk = ~clk;

    task automatic step();
        @(posedge clk);
        #1;
    endtask

    task automatic check_val(input string label, input logic [7:0] got, input logic [7:0] exp);
        if (got !== exp) begin
            errors++;
            $display("FAIL [%s]: got=%02h exp=%02h", label, got, exp);
        end
    endtask

    task automatic check_bit(input string label, input logic got, input logic exp);
        if (got !== exp) begin
            errors++;
            $display("FAIL [%s]: got=%b exp=%b", label, got, exp);
        end
    endtask

    initial begin
        $dumpfile("build/tb_tiny_queue.vcd");
        $dumpvars(0, tb_tiny_queue);

        // 1. Reset: queue starts empty, not full, pointers at 0
        rst  = 1'b1;
        push = 1'b0;
        pop  = 1'b0;
        din  = 8'h00;
        step();

        rst = 1'b0;
        check_bit("after rst empty", empty, 1'b1);
        check_bit("after rst full",  full,  1'b0);

        // 2. Push AA into slot 0 (read_slot is still 0, which holds 8'hxx until written)
        push = 1'b1;
        din  = 8'hAA;
        step();
        check_val("after 1st push dout", dout, 8'hAA);
        check_bit("after 1st push empty", empty, 1'b0);
        check_bit("after 1st push full",  full,  1'b0);

        // 3. Push BB into slot 1 (queue is now full: 2 items)
        din = 8'hBB;
        step();
        check_bit("after 2nd push full", full, 1'b1);

        // 4. Extra push CC while full -> ignored!
        din = 8'hCC;
        step();
        check_bit("still full after extra push", full, 1'b1);

        // 5. Pop first item (AA), then advance to BB
        push = 1'b0;
        pop  = 1'b1;
        check_val("before 1st pop dout", dout, 8'hAA);
        step(); // read_slot moves 0 -> 1, count 2 -> 1
        check_val("after 1st pop dout", dout, 8'hBB);
        check_bit("after 1st pop full", full, 1'b0);

        // 6. Pop second item (BB) -> queue becomes empty
        step(); // read_slot moves 1 -> 0, count 1 -> 0
        pop = 1'b0;
        check_bit("after 2nd pop empty", empty, 1'b1);

        if (errors == 0) $display("PASS");
        else             $display("FAILED: %0d errors", errors);
        $finish;
    end

endmodule