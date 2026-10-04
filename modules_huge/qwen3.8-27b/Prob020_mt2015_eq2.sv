module RefModule (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire eq0 = (A[0] == B[0]);
  wire eq1 = (A[1] == B[1]);
  assign z = eq0 & eq1;

endmodule
