module RefModule (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb begin
    out = 8'd0;
    foreach (in[i]) begin
      if (in[i])
        out = out + 8'd1;
    end
  end

endmodule
