module RefModule (
  input [7:0] in,
  output [31:0] out
);

  wire [23:0] pad = {24{in[7]}};
  assign out = {pad, in};

endmodule
