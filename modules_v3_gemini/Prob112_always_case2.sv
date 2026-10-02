module RefModule (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[0] = (~in[0] & in[1]) | (~in[0] & ~in[2] & in[3]);
  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);

endmodule
