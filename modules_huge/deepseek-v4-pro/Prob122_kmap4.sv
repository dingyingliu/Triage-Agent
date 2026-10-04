module RefModule (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire xor_ab;
  wire xor_cd;

  assign xor_ab = a ^ b;
  assign xor_cd = c ^ d;
  assign out = xor_ab ^ xor_cd;

endmodule
