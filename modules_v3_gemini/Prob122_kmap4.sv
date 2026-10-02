module RefModule (
  input a,
  input b,
  input c,
  input d,
  output wire out
);

  assign out = a ^ b ^ c ^ d;

endmodule
