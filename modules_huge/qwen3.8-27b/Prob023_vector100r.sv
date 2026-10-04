module RefModule (
  input  [99:0] in,
  output [99:0] out
);

  genvar g;
  generate
    for (g = 0; g < 100; g = g + 1) begin : bit_rev
      assign out[g] = in[99 - g];
    end
  endgenerate

endmodule
