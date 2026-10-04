module RefModule (
  input  x,
  input  y,
  output z
);

  wire xor_out;
  wire and_out;

  assign xor_out = x ^ y;
  assign and_out = xor_out & x;
  assign z       = and_out;

endmodule
