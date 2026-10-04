module RefModule (
  input x,
  input y,
  output z
);

  wire n1 = ~y;
  assign z = x & n1;

endmodule
