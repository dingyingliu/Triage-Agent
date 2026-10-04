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

  wire n1, n2, n3, n4;

  assign n1 = p1a & p1b & p1c;
  assign n2 = p1d & p1e & p1f;
  assign n3 = p2a & p2b;
  assign n4 = p2c & p2d;

  assign p1y = n1 | n2;
  assign p2y = n3 | n4;

endmodule
