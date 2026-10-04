module RefModule (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire w_ab;
  wire w_cd;

  assign w_ab = a || b;
  assign w_cd = c || d;
  assign q = w_ab && w_cd;

endmodule
