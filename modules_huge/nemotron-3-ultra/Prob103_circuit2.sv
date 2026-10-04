module RefModule (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire p1, p2, p3;
  assign p1 = a ^ b;
  assign p2 = p1 ^ c;
  assign p3 = p2 ^ d;
  assign q = ~p3;

endmodule
