module RefModule (
  input in1,
  input in2,
  input in3,
  output out
);

  wire eq_val;

  assign eq_val = in1 == in2;
  assign out = eq_val ^ in3;

endmodule
