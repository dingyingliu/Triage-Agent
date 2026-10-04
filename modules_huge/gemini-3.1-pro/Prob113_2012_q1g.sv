module RefModule (
  input [3:0] x,
  output f
);

  assign f = 16'hd073 >> x;

endmodule
