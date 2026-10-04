module RefModule (
  input a,
  input b,
  input c,
  output out
);

  wire term1 = a & ~b & ~c;
  wire term2 = ~a & b & ~c;
  wire term3 = ~a & ~b & c;
  wire term4 = a & b & ~c;
  wire term5 = a & ~b & c;
  wire term6 = ~a & b & c;
  wire term7 = a & b & c;

  assign out = term1 | term2 | term3 | term4 | term5 | term6 | term7;

endmodule
