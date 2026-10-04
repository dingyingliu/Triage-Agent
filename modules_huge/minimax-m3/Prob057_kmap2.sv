module TopModule (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire nb, nc, nd;
  wire t0, t1, t2, t3;

  assign nb = ~b;
  assign nc = ~c;
  assign nd = ~d;

  assign t0 = nc & nb;
  assign t1 = nd & ~a;
  assign t2 = a & c & d;
  assign t3 = b & c & d;

  assign out = t0 | t1 | t2 | t3;

endmodule
