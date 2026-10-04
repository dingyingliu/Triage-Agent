module RefModule (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire a0 = in[0];
  wire a1 = in[1];
  wire a2 = in[2];
  wire a3 = in[3];

  wire p01 = a0 & a1;
  wire p23 = a2 & a3;
  assign out_and = p01 & p23;

  wire s01 = a0 | a1;
  wire s23 = a2 | a3;
  assign out_or = s01 | s23;

  wire x01 = a0 ^ a1;
  wire x23 = a2 ^ a3;
  assign out_xor = x01 ^ x23;

endmodule
