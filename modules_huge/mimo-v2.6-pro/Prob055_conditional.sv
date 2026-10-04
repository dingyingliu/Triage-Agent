module RefModule (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab;
  wire [7:0] lo_cd;

  assign lo_ab = (a < b) ? a : b;
  assign lo_cd = (c < d) ? c : d;
  assign min = (lo_ab < lo_cd) ? lo_ab : lo_cd;

endmodule
