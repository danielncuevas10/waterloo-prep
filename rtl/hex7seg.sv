module hex7seg (
    input logic [3:0] hex,
    output logic [6:0] seg
);

    always_comb begin
        seg = 7'b1111111;

        case (hex)
            4'h0: seg = 7'b1000000;
            4'h7: seg = 7'b1111000;
            4'hb: seg = 7'b0000011;
            4'hF: seg = 7'b0001110;

            default: seg = 7'b0000000;
        endcase
    end
endmodule


// Testbench is NEXT