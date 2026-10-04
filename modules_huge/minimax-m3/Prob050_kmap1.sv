module RefModule (
  input a,
  input b,
  input c,
  output out
);

  wire any_two;

  assign any_two = a & b | b & c | a & c;
  assign out = a | b | c | (any_two & 1'b0);

endmodule
