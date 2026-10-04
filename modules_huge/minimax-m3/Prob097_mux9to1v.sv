module RefModule (
  input  [15:0] a,
  input  [15:0] b,
  input  [15:0] c,
  input  [15:0] d,
  input  [15:0] e,
  input  [15:0] f,
  input  [15:0] g,
  input  [15:0] h,
  input  [15:0] i,
  input  [3:0]  sel,
  output [15:0] out
);

  wire [15:0] lut [0:15];
  assign lut[4'h0] = a;
  assign lut[4'h1] = b;
  assign lut[4'h2] = c;
  assign lut[4'h3] = d;
  assign lut[4'h4] = e;
  assign lut[4'h5] = f;
  assign lut[4'h6] = g;
  assign lut[4'h7] = h;
  assign lut[4'h8] = i;
  assign lut[4'h9] = 16'hFFFF;
  assign lut[4'hA] = 16'hFFFF;
  assign lut[4'hB] = 16'hFFFF;
  assign lut[4'hC] = 16'hFFFF;
  assign lut[4'hD] = 16'hFFFF;
  assign lut[4'hE] = 16'hFFFF;
  assign lut[4'hF] = 16'hFFFF;

  assign out = lut[sel];

endmodule
