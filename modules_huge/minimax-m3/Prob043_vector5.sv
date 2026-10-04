module RefModule (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [24:0] lhs;

  assign lhs[24] = ~(a ^ a);
  assign lhs[23] = ~(a ^ b);
  assign lhs[22] = ~(a ^ c);
  assign lhs[21] = ~(a ^ d);
  assign lhs[20] = ~(a ^ e);
  assign lhs[19] = ~(b ^ a);
  assign lhs[18] = ~(b ^ b);
  assign lhs[17] = ~(b ^ c);
  assign lhs[16] = ~(b ^ d);
  assign lhs[15] = ~(b ^ e);
  assign lhs[14] = ~(c ^ a);
  assign lhs[13] = ~(c ^ b);
  assign lhs[12] = ~(c ^ c);
  assign lhs[11] = ~(c ^ d);
  assign lhs[10] = ~(c ^ e);
  assign lhs[9]  = ~(d ^ a);
  assign lhs[8]  = ~(d ^ b);
  assign lhs[7]  = ~(d ^ c);
  assign lhs[6]  = ~(d ^ d);
  assign lhs[5]  = ~(d ^ e);
  assign lhs[4]  = ~(e ^ a);
  assign lhs[3]  = ~(e ^ b);
  assign lhs[2]  = ~(e ^ c);
  assign lhs[1]  = ~(e ^ d);
  assign lhs[0]  = ~(e ^ e);

  assign out = lhs;

endmodule
