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

  wire g1, g2, g3, g4;

  assign g1 = p1a & p1b & p1c;
  assign g2 = p1d & p1e & p1f;
  assign g3 = p2a & p2b;
  assign g4 = p2c & p2d;

  assign p1y = g1 | g2;
  assign p2y = g3 | g4;

endmodule
