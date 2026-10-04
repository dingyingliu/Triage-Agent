module RefModule (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire [1:0] result_vec;
  assign result_vec = a + b + cin;
  assign cout = result_vec[1];
  assign sum  = result_vec[0];

endmodule
