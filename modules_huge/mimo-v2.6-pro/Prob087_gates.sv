module RefModule (
  input a,
  input b,
  output out_and,
  output out_or,
  output out_xor,
  output out_nand,
  output out_nor,
  output out_xnor,
  output out_anotb
);

  wire na, nb;
  assign na = ~a;
  assign nb = ~b;

  assign out_and    = ~(na | nb);
  assign out_or     = ~(na & nb);
  assign out_xor    = (a & nb) | (na & b);
  assign out_nand   = na | nb;
  assign out_nor    = na & nb;
  assign out_xnor   = (a & b) | (na & nb);
  assign out_anotb  = a & nb;

endmodule
