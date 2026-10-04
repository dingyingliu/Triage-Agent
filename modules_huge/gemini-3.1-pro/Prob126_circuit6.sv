module RefModule (
  input  [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[3'd0] = 16'h1232;
  assign lut[3'd1] = 16'haee0;
  assign lut[3'd2] = 16'h27d4;
  assign lut[3'd3] = 16'h5a0e;
  assign lut[3'd4] = 16'h2066;
  assign lut[3'd5] = 16'h64ce;
  assign lut[3'd6] = 16'hc526;
  assign lut[3'd7] = 16'h2f19;

  assign q = lut[a];

endmodule
