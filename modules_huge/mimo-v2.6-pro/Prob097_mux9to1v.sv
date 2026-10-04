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

  logic [15:0] src [0:8];

  assign src[0] = a;
  assign src[1] = b;
  assign src[2] = c;
  assign src[3] = d;
  assign src[4] = e;
  assign src[5] = f;
  assign src[6] = g;
  assign src[7] = h;
  assign src[8] = i;

  always_comb begin
    if (sel > 4'd8)
      out = 16'hFFFF;
    else
      out = src[sel[3:0]];
  end

endmodule
