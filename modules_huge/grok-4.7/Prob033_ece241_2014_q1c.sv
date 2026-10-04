module RefModule (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] total;
  wire same_sign;
  wire result_sign_differs;

  assign total = a + b;
  assign s = total;
  assign same_sign = (a[7] == b[7]);
  assign result_sign_differs = (a[7] != total[7]);
  assign overflow = same_sign & result_sign_differs;

endmodule
