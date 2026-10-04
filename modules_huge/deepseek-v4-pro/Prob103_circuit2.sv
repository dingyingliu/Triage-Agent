module RefModule (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire parity;
  wire not_a;

  assign not_a = ~a;
  assign parity = b ^ c ^ d;
  assign q = not_a ^ parity;

endmodule
