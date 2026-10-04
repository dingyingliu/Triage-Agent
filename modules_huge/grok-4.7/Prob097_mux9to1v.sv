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

  wire [15:0] pick [0:8];
  assign pick[0] = a;
  assign pick[1] = b;
  assign pick[2] = c;
  assign pick[3] = d;
  assign pick[4] = e;
  assign pick[5] = f;
  assign pick[6] = g;
  assign pick[7] = h;
  assign pick[8] = i;
  assign out = (sel < 4'd9) ? pick[sel] : 16'hFFFF;

endmodule
