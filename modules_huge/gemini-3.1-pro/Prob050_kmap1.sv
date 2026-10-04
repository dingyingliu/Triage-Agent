module RefModule (
  input a,
  input b,
  input c,
  output out
);

  wire [2:0] inputs_vec;
  assign inputs_vec = {a, b, c};

  assign out = (inputs_vec != 3'b000);

endmodule
