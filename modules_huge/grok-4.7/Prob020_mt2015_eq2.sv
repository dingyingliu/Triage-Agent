module RefModule (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire [1:0] mismatch;
  assign mismatch = A ^ B;
  assign z = ~(mismatch[1] | mismatch[0]);

endmodule
