module RefModule (
  input a,
  input b,
  input c,
  input d,
  output q
);
  wire w0, w1, w2;
  assign w0 = a ^ b;
  assign w1 = w0 ^ c;
  assign w2 = w1 ^ d;
  assign q = ~w2;
endmodule
