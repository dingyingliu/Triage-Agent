module RefModule (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] total;
  wire sign_a, sign_b, sign_sum;

  assign total = {1'b0, a} + {1'b0, b};
  assign s = total[7:0];
  assign sign_a = a[7];
  assign sign_b = b[7];
  assign sign_sum = total[7];

  assign overflow = (sign_a == sign_b) && (sign_sum != sign_a);

endmodule
