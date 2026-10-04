module RefModule (
  input  logic in1,
  input  logic in2,
  input  logic in3,
  output logic out
);

  logic xnor_res;

  assign xnor_res = ~(in1 ^ in2);
  assign out      = xnor_res ^ in3;

endmodule
