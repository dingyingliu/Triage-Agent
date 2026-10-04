module RefModule (
  input x,
  input y,
  output z
);

  wire a, b;
  assign a = x & ~y;
  assign b = ~x & y;
  assign z = a | (b & x);

endmodule
