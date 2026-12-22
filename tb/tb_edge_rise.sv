`timescale 1ns/1ps

module tb_edge_rise;

    logic clk;
    logic rst;
    logic sig_in;
    logic pulse_out;

    int errors = 0;

    edge_rise dut (
        .clk(clk),
        .rst(rst),
        .sig_in(sig_in),
        .pulse_out(pulse_out)
    );

    // 100 MHz clock -> 10 ns period (5 ns half-period)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic step();
        @(posedge clk);
        #1;
    endtask

    task automatic check_pulse(input logic expected, input string msg);
        if (pulse_out !== expected) begin
            $display("ERROR [%s]: got pulse_out=%b, expected=%b at t=%0t",
                     msg, pulse_out, expected, $time);
            errors++;
        end
    endtask

    initial begin
        // 1. Reset active
        rst = 1'b1;
        sig_in = 1'b0;
        step();
        check_pulse(1'b0, "during reset");

        // Release reset with sig_in still 0
        rst = 1'b0;
        step();
        check_pulse(1'b0, "idle low after reset");

        // 2. Rising edge (0 -> 1): sig_in is 1 while sig_prev is still 0
        sig_in = 1'b1;
        #1;
        check_pulse(1'b1, "first cycle of rising edge");

        // 3. Advance clock: now sig_prev latches 1, so pulse_out drops to 0
        step();
        check_pulse(1'b0, "held high cycle 2");

        step();
        check_pulse(1'b0, "held high cycle 3");

        // 4. Falling edge (1 -> 0): must stay 0
        sig_in = 1'b0;
        step();
        check_pulse(1'b0, "falling edge");

        // 5. Second rising edge (0 -> 1)
        sig_in = 1'b1;
        #1;
        check_pulse(1'b1, "second rising edge");

        step();
        check_pulse(1'b0, "after second rising edge");

        // 6. Reset asserted while sig_in is high
        rst = 1'b1;
        step();
        check_pulse(1'b0, "reset while input high");

        rst = 1'b0;
        sig_in = 1'b0;
        step();

        if (errors == 0) begin
            $display("PASS: tb_edge_rise");
        end else begin
            $display("FAIL: tb_edge_rise with %0d errors", errors);
        end
        $finish;
    end

endmodule