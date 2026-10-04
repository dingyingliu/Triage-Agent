module RefModule (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output reg [7:0] min
);

  wire [7:0] stage0_winner;
  wire [7:0] stage1_winner;

  assign stage0_winner = (a < b) ? a : b;
  assign stage1_winner = (c < d) ? c : d;
  assign min = (stage0_winner < stage1_winner) ? stage0_winner : stage1_winner;

endmodule
