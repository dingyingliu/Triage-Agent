module RefModule (
  input [99:0] in,
  output reg [99:0] out
);

  genvar idx;
  generate
    for (idx = 0; idx < 100; idx = idx + 1) begin : gen_bit_reverse
      assign out[idx] = in[99 - idx];
    end
  endgenerate

endmodule
