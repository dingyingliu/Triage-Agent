module RefModule (
  input x,
  input y,
  output z
);

  wire nand_xy;
  wire xor_xy;

  assign nand_xy = ~(x & y);
  assign xor_xy  = x ^ y;
  assign z       = xor_xy & x;

endmodule
