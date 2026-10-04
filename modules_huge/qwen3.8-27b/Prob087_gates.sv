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

  wire p = a & b;
  wire q = a | b;
  wire r = a ^ b;

  assign out_and  = p;
  assign out_or   = q;
  assign out_xor  = r;
  assign out_nand = ~p;
  assign out_nor  = ~q;
  assign out_xnor = ~r;
  assign out_anotb = a & ~b;

endmodule
