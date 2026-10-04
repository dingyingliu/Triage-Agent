module RefModule (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire n_a, n_b, n_c, n_d;
  wire term0, term1, term2, term3;

  assign n_a = ~a;
  assign n_b = ~b;
  assign n_c = ~c;
  assign n_d = ~d;

  assign term0 = n_c & n_b;
  assign term1 = n_d & n_a;
  assign term2 = a & c & d;
  assign term3 = b & c & d;

  assign out = term0 | term1 | term2 | term3;

endmodule
