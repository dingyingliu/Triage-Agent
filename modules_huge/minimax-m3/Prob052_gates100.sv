module RefModule (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  reg a_result;
  reg o_result;
  reg x_result;
  integer k;

  always @(*) begin
    a_result = 1'b1;
    o_result = 1'b0;
    x_result = 1'b0;
    for (k = 0; k < 100; k = k + 1) begin
      a_result = a_result & in[k];
      o_result = o_result | in[k];
      x_result = x_result ^ in[k];
    end
  end

  assign out_and = a_result;
  assign out_or = o_result;
  assign out_xor = x_result;

endmodule
