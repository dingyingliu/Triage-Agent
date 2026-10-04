module RefModule (
  input [2:0] in,
  output [1:0] out
);

  wire [1:0] p01 = in[0] + in[1];
  wire [1:0] p   = p01 + in[2];

  assign out = p;

endmodule
