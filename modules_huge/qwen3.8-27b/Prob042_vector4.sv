module RefModule (
  input [7:0] in,
  output [31:0] out
);

  wire sign_bit = in[7];
  wire [23:0] upper = {24{sign_bit}};
  assign out = {upper, in};

endmodule
