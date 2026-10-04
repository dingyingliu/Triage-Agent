module RefModule (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] diff;
  assign diff = A ^ B;
  assign z = ~(diff[0] | diff[1]);

endmodule
