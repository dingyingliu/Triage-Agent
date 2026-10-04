module RefModule (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] wide = a + b;
  wire [7:0] low = wide[7:0];
  wire [7:0] high = wide[8:1];

  assign s = low;
  assign overflow = (a[7] == b[7]) && (high[7] != low[7]);

endmodule
