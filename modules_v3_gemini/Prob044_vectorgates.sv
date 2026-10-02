module RefModule (
  input [2:0] a,
  input [2:0] b,
  output logic [2:0] out_or_bitwise,
  output logic out_or_logical,
  output logic [5:0] out_not
);

  always_comb begin
    out_or_bitwise = a | b;
    out_or_logical = (|a) | (|b);
    out_not[5:3] = b ^ 3'b111;
    out_not[2:0] = a ^ 3'b111;
  end

endmodule
