module RefModule (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire term1, term2;

  and g1 (term1, a, b);
  and g2 (term2, c, d);
  or  g3 (out, term1, term2);
  not g4 (out_n, out);

endmodule
