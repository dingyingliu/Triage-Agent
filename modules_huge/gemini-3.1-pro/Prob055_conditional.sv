module RefModule (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] w_ab;
  wire [7:0] w_cd;

  assign w_ab = (a < b) ? a : b;
  assign w_cd = (c < d) ? c : d;
  assign min = (w_ab < w_cd) ? w_ab : w_cd;

endmodule
