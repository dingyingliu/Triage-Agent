module RefModule (
  input p1a,
  input p1b,
  input p1c,
  input p1d,
  input p1e,
  input p1f,
  output p1y,
  input p2a,
  input p2b,
  input p2c,
  input p2d,
  output p2y
);

  wire p1_first_conj;
  wire p1_second_conj;
  wire p2_first_conj;
  wire p2_second_conj;

  assign p1_first_conj  = p1a & p1b & p1c;
  assign p1_second_conj = p1d & p1e & p1f;
  assign p2_first_conj  = p2a & p2b;
  assign p2_second_conj = p2c & p2d;

  assign p1y = p1_first_conj  | p1_second_conj;
  assign p2y = p2_first_conj  | p2_second_conj;

endmodule
