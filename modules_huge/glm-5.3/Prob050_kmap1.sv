module RefModule (
  input a,
  input b,
  input c,
  output out
);

  wire w1 = ~a;
  wire w2 = b | c;
  wire w3 = ~(w1 & ~w2);

  assign out = w3;

endmodule
