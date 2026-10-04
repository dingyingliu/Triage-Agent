module RefModule (
  input a,
  input b,
  input c,
  output out
);

  wire term_a, term_b, term_c;
  assign term_a = a;
  assign term_b = b;
  assign term_c = c;
  assign out = term_a | term_b | term_c;

endmodule
