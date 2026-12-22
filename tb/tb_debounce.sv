`timescale 1ns/1ps

module tb_debounce;
    localparam int STABLE_CYCLES = 4;

    logic clk;
    logic rst;
    logic noisy_in;
    logic pulse;
    logic clean_out;

    int errors = 0;
    int pulse_count_during_press = 0;

    // Device Under Test (DUT)
    debounce #(
        .STABLE_CYCLES(STABLE_CYCLES)
    ) dut (
        .clk       (clk),
        .rst       (rst),
        .noisy_in  (noisy_in),
        .pulse     (pulse),
        .clean_out (clean_out)
    );

    // 100 MHz-style simulation clock: toggles every 5 ns -> 10 ns period
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Helper task: wait N rising edges and check that pulse never fires
    task automatic check_no_pulse(input int cycles, input string label);
        for (int i = 0; i < cycles; i++) begin
            @(posedge clk);
            #1; // Let flip-flops and combinational outputs settle after the edge
            if (pulse !== 1'b0) begin
                $display("FAIL [%s]: unexpected pulse=%b at cycle %0d", label, pulse, i);
                errors++;
            end
        end
    endtask

    initial begin
        // Optional waveform dump if you open GTKWave later
        $dumpfile("tb_debounce.vcd");
        $dumpvars(0, tb_debounce);

        // 1. Reset phase
        rst = 1'b1;
        noisy_in = 1'b0;
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        // Confirm idle state after reset
        check_no_pulse(3, "idle_after_reset");
        if (clean_out !== 1'b0) begin
            $display("FAIL: clean_out should be 0 after reset, got %b", clean_out);
            errors++;
        end

        // 2. Glitch / bounce test: shorter than STABLE_CYCLES, should be ignored
        @(negedge clk); noisy_in = 1'b1;
        repeat (STABLE_CYCLES - 1) @(posedge clk); // Too short to commit
        @(negedge clk); noisy_in = 1'b0;
        check_no_pulse(STABLE_CYCLES + 3, "short_glitch");
        if (clean_out !== 1'b0) begin
            $display("FAIL: glitch changed clean_out to %b", clean_out);
            errors++;
        end

        // 3. Real press + hold: count every cycle where pulse == 1
        pulse_count_during_press = 0;
        @(negedge clk); noisy_in = 1'b1;

        for (int i = 0; i < STABLE_CYCLES + 8; i++) begin
            @(posedge clk);
            #1;
            if (pulse === 1'b1) begin
                pulse_count_during_press++;
            end
        end

        if (clean_out !== 1'b1) begin
            $display("FAIL: expected clean_out=1 after sustained press, got %b", clean_out);
            errors++;
        end
        if (pulse_count_during_press !== 1) begin
            $display("FAIL: expected exactly 1 pulse on press, got %0d", pulse_count_during_press);
            errors++;
        end

        // 4. Release test: should return to 0 and NOT pulse on falling edge
        @(negedge clk); noisy_in = 1'b0;
        check_no_pulse(STABLE_CYCLES + 6, "release_edge");
        if (clean_out !== 1'b0) begin
            $display("FAIL: expected clean_out=0 after release, got %b", clean_out);
            errors++;
        end

        // Final verdict
        if (errors == 0) begin
            $display("PASS: tb_debounce (STABLE_CYCLES=%0d)", STABLE_CYCLES);
        end else begin
            $display("FAIL: tb_debounce had %0d error(s)", errors);
        end

        $finish;
    end
endmodule