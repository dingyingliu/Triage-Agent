module RefModule (
  input  [99:0] in,
  output [99:0] out
);

  genvar idx;
  generate
    for (idx = 0; idx < 100; idx = idx + 1) begin : bit_reversal
      assign out[idx] = in[99 - idx];
    end
  endgenerate

endmodule
