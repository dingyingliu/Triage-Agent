module RefModule (
  input p1a,
  input p1b,
  input p1c,
  input p1d,
  input p1e,
  input p1f,
  output p1y,
  input p2a,
  input p2b,
  input p2c,
  input p2d,
  output p2y
);

  wire and3_lo, and3_hi, and2_lo, and2_hi;

  assign and3_lo = p1a & p1b & p1c;
  assign and3_hi = p1d & p1e & p1f;
  assign and2_lo = p2a & p2b;
  assign and2_hi = p2c & p2d;
  assign p1y = and3_lo | and3_hi;
  assign p2y = and2_lo | and2_hi;

endmodule
