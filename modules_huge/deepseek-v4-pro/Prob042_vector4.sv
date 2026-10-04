module RefModule (
  input [7:0] in,
  output [31:0] out
);

  wire sign;
  wire [23:0] extension;
  wire [31:0] result;

  assign sign = in[7];
  assign extension = {24{sign}};
  assign result = {extension, in};
  assign out = result;

endmodule
