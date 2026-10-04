module RefModule (
  input  [99:0] in,
  output logic [99:0] out_both,
  output logic [99:0] out_any,
  output logic [99:0] out_different
);

  always_comb begin
    for (int i = 0; i < 100; i++) begin
      if (i == 99) begin
        out_both[i] = 1'b0;
        out_different[i] = in[i] ^ in[0];
      end else begin
        out_both[i] = in[i] & in[i+1];
        out_different[i] = in[i] ^ in[i+1];
      end

      if (i == 0) begin
        out_any[i] = 1'b0;
      end else begin
        out_any[i] = in[i] | in[i-1];
      end
    end
  end

endmodule
