module RefModule (
  input  a,
  input  b,
  input  cin,
  output cout,
  output sum
);

  wire axorb;

  assign axorb = a ^ b;
  assign sum = axorb ^ cin;
  assign cout = (a & b) | (axorb & cin);

endmodule
