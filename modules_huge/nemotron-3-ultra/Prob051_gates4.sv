module RefModule (
  input  logic [3:0] in,
  output logic       out_and,
  output logic       out_or,
  output logic       out_xor
);

  logic and_res, or_res, xor_res;

  always_comb begin
    and_res = 1'b1;
    or_res  = 1'b0;
    xor_res = 1'b0;
    for (int i = 0; i < 4; i++) begin
      and_res &= in[i];
      or_res  |= in[i];
      xor_res ^= in[i];
    end
  end

  assign out_and = and_res;
  assign out_or  = or_res;
  assign out_xor = xor_res;

endmodule
