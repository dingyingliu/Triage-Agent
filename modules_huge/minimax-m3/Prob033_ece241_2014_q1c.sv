module RefModule (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] extended;
  assign extended = {a[7], a} + {b[7], b};
  assign s = extended[7:0];

  wire sign_a, sign_s, sign_match_inputs;
  assign sign_a = a[7];
  assign sign_s = extended[7];
  assign sign_match_inputs = ~(a[7] ^ b[7]);
  assign overflow = sign_match_inputs & (sign_a ^ sign_s);

endmodule
