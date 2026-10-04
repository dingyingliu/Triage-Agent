module RefModule (
  input  logic [99:0] in,
  output logic        out_and,
  output logic        out_or,
  output logic        out_xor
);

  logic and_red, or_red, xor_red;

  always_comb begin
    and_red = 1'b1;
    or_red  = 1'b0;
    xor_red = 1'b0;
    for (int i = 0; i < 100; i++) begin
      and_red &= in[i];
      or_red  |= in[i];
      xor_red ^= in[i];
    end
  end

  assign out_and = and_red;
  assign out_or  = or_red;
  assign out_xor = xor_red;

endmodule
