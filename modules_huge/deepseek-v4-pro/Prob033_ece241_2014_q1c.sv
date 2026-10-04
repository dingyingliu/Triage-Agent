module RefModule (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] sum_result;
  wire carry_out;
  wire sign_a, sign_b, sign_s;

  assign sign_a = a[7];
  assign sign_b = b[7];
  assign {carry_out, sum_result} = a + b;
  assign s = sum_result;
  assign sign_s = sum_result[7];
  assign overflow = (sign_a == sign_b) && (sign_a != sign_s);

endmodule
