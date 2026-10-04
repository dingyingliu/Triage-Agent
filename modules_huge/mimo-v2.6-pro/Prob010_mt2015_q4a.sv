module RefModule (
  input x,
  input y,
  output z
);

  wire diff;
  assign diff = x ^ y;
  assign z = diff & x;

endmodule
