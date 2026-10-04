module RefModule (
  input in1,
  input in2,
  input in3,
  output logic out
);

  logic xnor_result;

  always_comb begin
    case ({in1, in2})
      2'b00: xnor_result = 1'b1;
      2'b01: xnor_result = 1'b0;
      2'b10: xnor_result = 1'b0;
      2'b11: xnor_result = 1'b1;
    endcase
  end

  assign out = xnor_result ^ in3;

endmodule
