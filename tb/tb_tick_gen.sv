module tb_tick_gen;
    localparam int COUNT_MAX = 9;
    localparam int PERIOD    = COUNT_MAX + 1;
    
    logic clk;
    logic rst;
    logic tick;

    int errors = 0;
    int tick_count = 0;
    int clocks_since_tick = 0;
    logic prev_tick = 1'b0;

    tick_gen #(.COUNT_MAX(COUNT_MAX))
    dut (
        .clk(clk),
        .rst(rst),
        .tick(tick)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin

        rst = 1'b1;
        repeat (2) @(posedge clk);
        rst = 1'b0;

        for(int cyc = 0; cyc < 35; cyc++) begin
            @(posedge clk);
            #1;

            if (tick && prev_tick) begin
                errors++;
                $display("FAIL errors=%0d", errors);
            end

            if (tick) begin
                tick_count++;

                if (tick_count > 1 && clocks_since_tick != (PERIOD - 1)) begin
                    $display("Fail cycle %0d", PERIOD -1, clocks_since_tick);
                    errors++;
                end
                clocks_since_tick = 0;
            end else begin
                clocks_since_tick++;
            end

            prev_tick = tick;
        end

        if (errors == 0 && tick_count >= 2) begin
            $display("PASS: tb_tick_gen ticks=%0d period=%0d", tick_count, PERIOD);
        end else begin
            $display("FAIL: %0d errors found", errors);
        end

        $finish;
    end
endmodule


