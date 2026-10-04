module RefModule (
  input [31:0] in,
  output [31:0] out
);

  wire [7:0] b0, b1, b2, b3;

  assign b0 = in[7:0];
  assign b1 = in[15:8];
  assign b2 = in[23:16];
  assign b3 = in[31:24];

  assign out[7:0]   = b3;
  assign out[15:8]  = b2;
  assign out[23:16] = b1;
  assign out[31:24] = b0;

endmodule
