module RefModule (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'b11);
  assign out_or  = (lo_pair != 2'b00) | (hi_pair != 2'b00);
  assign out_xor = (lo_pair[0] ^ lo_pair[1]) ^ (hi_pair[0] ^ hi_pair[1]);

endmodule
