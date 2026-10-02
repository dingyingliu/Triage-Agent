module RefModule (
  input  [3:0] x,
  output logic f
);

  assign f = 16'b1101_0000_0111_0011 >> x;

endmodule
