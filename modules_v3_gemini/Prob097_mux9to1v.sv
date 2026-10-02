module RefModule (
  input [15:0] a,
  input [15:0] b,
  input [15:0] c,
  input [15:0] d,
  input [15:0] e,
  input [15:0] f,
  input [15:0] g,
  input [15:0] h,
  input [15:0] i,
  input [3:0] sel,
  output logic [15:0] out
);

  wire [15:0] data_lut [0:15];

  assign data_lut[0]  = a;
  assign data_lut[1]  = b;
  assign data_lut[2]  = c;
  assign data_lut[3]  = d;
  assign data_lut[4]  = e;
  assign data_lut[5]  = f;
  assign data_lut[6]  = g;
  assign data_lut[7]  = h;
  assign data_lut[8]  = i;
  assign data_lut[9]  = 16'hFFFF;
  assign data_lut[10] = 16'hFFFF;
  assign data_lut[11] = 16'hFFFF;
  assign data_lut[12] = 16'hFFFF;
  assign data_lut[13] = 16'hFFFF;
  assign data_lut[14] = 16'hFFFF;
  assign data_lut[15] = 16'hFFFF;

  assign out = data_lut[sel];

endmodule
