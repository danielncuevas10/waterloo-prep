module latch_demo (
    input logic en,
    input logic [7:0] din,
    output logic [7:0] bad,
    output logic [7:0] good
);

    always_comb begin
        if (en) bad = din;
    end

    always_comb begin
        good = 8'h00;
        if (en) good = din;
    end
endmodule