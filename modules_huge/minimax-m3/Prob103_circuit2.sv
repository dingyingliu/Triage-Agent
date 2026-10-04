module RefModule (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire [3:0] vec;
  wire t1, t2, f;
  assign vec = {a, b, c, d};
  assign t1 = vec[0] ^ vec[1];
  assign t2 = vec[2] ^ vec[3];
  assign f = t1 ^ t2;
  assign q = ~f;

endmodule
