module RefModule (
  input [7:0] in,
  output logic [31:0] out
);

  always_comb begin
    out = 32'(signed'(in));
  end

endmodule
