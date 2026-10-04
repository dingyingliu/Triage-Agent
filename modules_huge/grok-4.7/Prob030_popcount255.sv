module RefModule (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb out = $countones(in);

endmodule
