module RefModule (
  input [2:0] sel,
  input [3:0] data0,
  input [3:0] data1,
  input [3:0] data2,
  input [3:0] data3,
  input [3:0] data4,
  input [3:0] data5,
  output [3:0] out
);

  wire [3:0] bank [0:5];
  assign bank[0] = data0;
  assign bank[1] = data1;
  assign bank[2] = data2;
  assign bank[3] = data3;
  assign bank[4] = data4;
  assign bank[5] = data5;

  assign out = (sel < 3'd6) ? bank[sel] : 4'b0;

endmodule
