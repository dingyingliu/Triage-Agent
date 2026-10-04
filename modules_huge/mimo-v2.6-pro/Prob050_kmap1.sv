module RefModule (
  input a,
  input b,
  input c,
  output out
);

  logic [7:0] lut;

  always_comb begin
    case ({a, b, c})
      3'b000: lut = 8'b00000001;
      3'b001: lut = 8'b00000010;
      3'b010: lut = 8'b00000100;
      3'b011: lut = 8'b00001000;
      3'b100: lut = 8'b00010000;
      3'b101: lut = 8'b00100000;
      3'b110: lut = 8'b01000000;
      3'b111: lut = 8'b10000000;
    endcase
  end

  assign out = |lut[7:1];

endmodule
