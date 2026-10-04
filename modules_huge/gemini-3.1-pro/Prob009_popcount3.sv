module RefModule (
  input  [2:0] in,
  output [1:0] out
);

  wire b0;
  wire b1;
  wire b2;

  assign b0 = in[0];
  assign b1 = in[1];
  assign b2 = in[2];

  assign out[0] = b0 ^ b1 ^ b2;
  assign out[1] = (b0 & b1) | (b1 & b2) | (b0 & b2);

endmodule
