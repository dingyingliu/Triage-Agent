module RefModule (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [4:0] row0, row1, row2, row3, row4;
  wire [4:0] col;

  assign col = {a, b, c, d, e};
  assign row0 = {5{a}};
  assign row1 = {5{b}};
  assign row2 = {5{c}};
  assign row3 = {5{d}};
  assign row4 = {5{e}};

  assign out[24:20] = ~(row0 ^ col);
  assign out[19:15] = ~(row1 ^ col);
  assign out[14:10] = ~(row2 ^ col);
  assign out[9:5]   = ~(row3 ^ col);
  assign out[4:0]   = ~(row4 ^ col);

endmodule
