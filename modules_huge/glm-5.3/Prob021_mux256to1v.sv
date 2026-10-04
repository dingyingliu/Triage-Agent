module RefModule (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [1023:0] data = in;
  wire [7:0] idx = sel;

  assign out = data[idx*4 +: 4];

endmodule
