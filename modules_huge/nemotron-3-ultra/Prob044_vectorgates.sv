module RefModule (
  input  logic [2:0] a,
  input  logic [2:0] b,
  output logic [2:0] out_or_bitwise,
  output logic       out_or_logical,
  output logic [5:0] out_not
);

  logic [2:0] a_inv, b_inv;

  assign a_inv = ~a;
  assign b_inv = ~b;

  assign out_or_bitwise = a | b;
  assign out_or_logical = |a | |b;
  assign out_not        = {b_inv, a_inv};

endmodule
