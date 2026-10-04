module RefModule (
  input in1,
  input in2,
  input in3,
  output logic out
);

  logic nxor_ab;

  always_comb begin
    nxor_ab = (in1 == in2);
    out = nxor_ab ^ in3;
  end

endmodule
