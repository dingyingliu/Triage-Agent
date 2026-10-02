module RefModule (
  input [99:0] in,
  output logic out_and,
  output logic out_or,
  output logic out_xor
);

  always_comb begin
    out_and = (in == {100{1'b1}});
    out_or  = (in != 100'd0);
    out_xor = in[0];
    for (int idx = 1; idx < 100; idx++) begin
      out_xor ^= in[idx];
    end
  end

endmodule
