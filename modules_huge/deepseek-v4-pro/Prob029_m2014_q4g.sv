module RefModule (
  input  in1,
  input  in2,
  input  in3,
  output logic out
);

  wire xnor_result;
  assign xnor_result = in1 == in2;
  assign out = xnor_result ^ in3;

endmodule
