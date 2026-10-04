module RefModule (
  input a,
  input b,
  input c,
  output out
);

  wire n1 = a | b;
  wire n2 = n1 | c;
  assign out = n2;

endmodule
