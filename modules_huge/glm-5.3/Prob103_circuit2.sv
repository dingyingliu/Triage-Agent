module RefModule (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire w1 = a ^ b;
  wire w2 = c ^ d;
  wire w3 = w1 ^ w2;

  assign q = ~w3;

endmodule
