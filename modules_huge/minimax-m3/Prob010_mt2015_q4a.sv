module RefModule (
  input  x,
  input  y,
  output z
);

  wire xor_xy;
  wire and_x;

  assign xor_xy = x ^ y;
  assign and_x  = xor_xy & x;
  assign z      = and_x;

endmodule
