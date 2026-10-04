module RefModule (
  input [254:0] in,
  output [7:0] out
);

  wire [7:0] partial_sums [0:255];

  assign partial_sums[0] = 8'd0;

  genvar idx;
  generate
    for (idx = 0; idx < 255; idx = idx + 1) begin : accumulate
      assign partial_sums[idx + 1] = partial_sums[idx] + {7'b0, in[idx]};
    end
  endgenerate

  assign out = partial_sums[255];

endmodule
