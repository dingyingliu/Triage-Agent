module RefModule (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire a, b, c, d;
  assign a = in[3];
  assign b = in[2];
  assign c = in[1];
  assign d = in[0];

  assign out_and = a & b & c & d;
  assign out_or  = a | b | c | d;
  assign out_xor = a ^ b ^ c ^ d;

endmodule
