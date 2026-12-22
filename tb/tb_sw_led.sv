module tb_sw_led;
    logic sw0;
    logic led0;
    int   errors = 0;

    // Instantiate the design under test (DUT)
    sw_led dut (
        .sw0  (sw0),
        .led0 (led0)
    );

    initial begin
        $dumpfile("build/tb_sw_led.vcd");
        $dumpvars(0, tb_sw_led);
        // Test case 1: switch OFF -> LED should be OFF
        sw0 = 1'b0;
        #10;
        if (led0 !== 1'b0) begin
            $display("FAIL: sw0=0 expected led0=0, got %b", led0);
            errors++;
        end

        // Test case 2: switch ON -> LED should be ON
        sw0 = 1'b1;
        #10;
        if (led0 !== 1'b1) begin
            $display("FAIL: sw0=1 expected led0=1, got %b", led0);
            errors++;
        end

        if (errors == 0) begin
            $display("PASS: tb_sw_led passed all checks.");
        end else begin
            $display("FAIL: %0d error(s) found.", errors);
        end

        $finish;
    end
endmodule