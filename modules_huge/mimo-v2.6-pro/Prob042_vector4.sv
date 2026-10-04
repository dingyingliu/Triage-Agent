module RefModule (
  input [7:0] in,
  output [31:0] out
);

  wire sign;
  assign sign = in[7];

  assign out = { sign, sign, sign, sign, sign, sign, sign, sign,
                 sign, sign, sign, sign, sign, sign, sign, sign,
                 sign, sign, sign, sign, sign, sign, sign, sign,
                 in };

endmodule
