module RefModule (
  input a,
  input b,
  input c,
  input d,
  output logic q
);

  always_comb begin
    q = ~(^{a, b, c, d});
  end

endmodule
