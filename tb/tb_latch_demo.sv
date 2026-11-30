`timescale 1ps/1ps

module tb_latch_demo;

    logic en;
    logic [7:0] din;
    logic [7:0] bad;
    logic [7:0] good;

    latch_demo dut (
        .en(en),
        .din(din),
        .bad(bad),
        .good(good)
    );

    initial begin
        en = 1'b1;
        din = 8'hAA;
        #1;
        $display("Step 1 (en=%b din=%h): bad=%h good=%h", en, din, bad, good);

        en = 1'b0;
        din = 8'h55;
        #1;
        $display("Step 2 (en=%b din=%h): bad=%h good=%h", en, din, bad, good);

        $finish;
    end
endmodule