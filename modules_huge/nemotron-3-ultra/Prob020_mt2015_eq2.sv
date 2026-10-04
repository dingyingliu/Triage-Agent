module RefModule (
  input  logic [1:0] A,
  input  logic [1:0] B,
  output logic       z
);

  logic eq_high, eq_low;

  assign eq_high = (A[1] == B[1]);
  assign eq_low  = (A[0] == B[0]);
  assign z       = eq_high & eq_low;

endmodule
