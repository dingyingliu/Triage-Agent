module RefModule (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  wire [1023:0] shifted;
  assign shifted = in >> (sel * 4);
  assign out = shifted[3:0];

endmodule
