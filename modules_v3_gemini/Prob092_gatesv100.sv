module RefModule (
  input  [99:0] in,
  output logic [99:0] out_both,
  output logic [99:0] out_any,
  output logic [99:0] out_different
);

  always_comb begin
    for (int idx = 0; idx < 100; idx++) begin
      if (idx == 99) begin
        out_both[idx] = 1'b0;
        out_different[idx] = in[99] ^ in[0];
      end else begin
        out_both[idx] = in[idx] & in[idx + 1];
        out_different[idx] = in[idx] ^ in[idx + 1];
      end

      if (idx == 0) begin
        out_any[idx] = 1'b0;
      end else begin
        out_any[idx] = in[idx] | in[idx - 1];
      end
    end
  end

endmodule
