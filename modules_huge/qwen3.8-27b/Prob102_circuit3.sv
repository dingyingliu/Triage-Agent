module RefModule (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire lo = a | b;
  wire hi = c | d;
  assign q = lo & hi;

endmodule
