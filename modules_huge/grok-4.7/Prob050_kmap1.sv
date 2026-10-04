module RefModule (
  input a,
  input b,
  input c,
  output out
);

  logic n0, n1, n2;

  assign n0 = ~a;
  assign n1 = ~b;
  assign n2 = ~c;
  assign out = ~(n0 & n1 & n2);

endmodule
