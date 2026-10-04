module RefModule (
  input a,
  input b,
  input c,
  input d,
  output out
);

  wire t1 = ~c & ~b;
  wire t2 = ~d & ~a;
  wire t3 = a & c & d;
  wire t4 = b & c & d;

  assign out = t1 | t2 | t3 | t4;

endmodule
