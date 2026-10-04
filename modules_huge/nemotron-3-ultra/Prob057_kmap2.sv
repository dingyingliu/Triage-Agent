module RefModule (
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  output logic out
);

  logic term1, term2, term3, term4;

  assign term1 = ~c & ~b;
  assign term2 = ~d & ~a;
  assign term3 = a & c & d;
  assign term4 = b & c & d;

  assign out = term1 | term2 | term3 | term4;

endmodule
