module RefModule (
  input  logic [7:0] a,
  input  logic [7:0] b,
  output logic [7:0] s,
  output logic       overflow
);

  logic [8:0] sum_ext;
  logic       sign_a, sign_b, sign_s;

  assign sum_ext = a + b;
  assign s       = sum_ext[7:0];

  assign sign_a  = a[7];
  assign sign_b  = b[7];
  assign sign_s  = s[7];

  assign overflow = (sign_a == sign_b) && (sign_a != sign_s);

endmodule
