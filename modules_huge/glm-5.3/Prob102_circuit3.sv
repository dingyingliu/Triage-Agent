module RefModule (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire p = ~(~a & ~b);
  wire r = ~(~c & ~d);

  assign q = p & r;

endmodule
