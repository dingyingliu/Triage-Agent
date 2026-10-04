module RefModule (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] total;
  wire sign_a = a[7];
  wire sign_b = b[7];
  wire sign_s = s[7];

  assign total = a + b;
  assign s = total[7:0];
  assign overflow = (sign_a == sign_b) && (sign_a != sign_s);

endmodule
