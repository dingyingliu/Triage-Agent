module RefModule (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire diff_bit0;
  wire diff_bit1;

  assign diff_bit0 = A[0] ^ B[0];
  assign diff_bit1 = A[1] ^ B[1];
  assign z = ~(diff_bit0 | diff_bit1);

endmodule
