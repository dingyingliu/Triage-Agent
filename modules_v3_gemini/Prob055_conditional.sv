module RefModule (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output reg [7:0] min
);

  wire [7:0] m0 = (a < b) ? a : b;
  wire [7:0] m1 = (c < d) ? c : d;

  assign min = (m0 < m1) ? m0 : m1;

endmodule
