module RefModule (
  input  logic p1a,
  input  logic p1b,
  input  logic p1c,
  input  logic p1d,
  input  logic p1e,
  input  logic p1f,
  output logic p1y,
  input  logic p2a,
  input  logic p2b,
  input  logic p2c,
  input  logic p2d,
  output logic p2y
);

  logic a1, a2, a3, a4;

  assign a1 = p1a & p1b & p1c;
  assign a2 = p1d & p1e & p1f;
  assign a3 = p2a & p2b;
  assign a4 = p2c & p2d;

  assign p1y = a1 | a2;
  assign p2y = a3 | a4;

endmodule
