module RefModule (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire ab_term;
  wire cd_term;

  assign ab_term = a && b;
  assign cd_term = c && d;
  assign out = ab_term || cd_term;
  assign out_n = ~out;

endmodule
