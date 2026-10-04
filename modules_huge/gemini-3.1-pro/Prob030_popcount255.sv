module RefModule (
  input  [254:0] in,
  output logic [7:0] out
);

  integer idx;

  always_comb begin
    out = 8'd0;
    for (idx = 254; idx >= 0; idx = idx - 1) begin
      if (in[idx]) begin
        out = out + 8'd1;
      end
    end
  end

endmodule
