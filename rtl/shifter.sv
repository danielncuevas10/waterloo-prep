module shifter (
    input logic [7:0] din,
    input logic [2:0] amt,
    input logic [1:0] mode,
    output logic [7:0] dout
);

    always_comb begin
        dout = 8'h00;
        case (mode)
            2'b00: dout = din << amt;
            2'b01: dout = din >> amt;
            2'b10: dout = $signed(din) >>> amt;
            2'b11: dout = din << amt;
            default: dout = 8'h00;
        endcase
    end
endmodule
