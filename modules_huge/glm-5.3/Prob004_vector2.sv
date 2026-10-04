module RefModule (
  input [31:0] in,
  output [31:0] out
);

  wire [31:0] swapped;
  genvar g;

  generate
    for (g = 0; g < 4; g = g + 1) begin : byteswap
      assign swapped[g*8 +: 8] = in[31 - g*8 -: 8];
    end
  endgenerate

  assign out = swapped;

endmodule
