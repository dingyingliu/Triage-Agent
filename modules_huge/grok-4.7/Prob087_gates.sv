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

  wire both, either, differ, a_only;

  assign both = a & b;
  assign either = a | b;
  assign differ = a ^ b;
  assign a_only = a & ~b;
  assign out_and = both;
  assign out_or = either;
  assign out_xor = differ;
  assign out_nand = ~both;
  assign out_nor = ~either;
  assign out_xnor = ~differ;
  assign out_anotb = a_only;

endmodule
