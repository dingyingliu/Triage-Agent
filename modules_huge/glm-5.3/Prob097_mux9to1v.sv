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
  output [15:0] out
);

  wire [15:0] bank [0:8];
  assign bank[0] = a;
  assign bank[1] = b;
  assign bank[2] = c;
  assign bank[3] = d;
  assign bank[4] = e;
  assign bank[5] = f;
  assign bank[6] = g;
  assign bank[7] = h;
  assign bank[8] = i;

  assign out = (sel < 4'd9) ? bank[sel[3:0]] : 16'hFFFF;

endmodule
