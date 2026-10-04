module RefModule (
  input in1,
  input in2,
  input in3,
  output out
);
  wire stage_one;
  wire stage_two;
  assign stage_one = !(in1 ^ in2);
  assign stage_two = stage_one ^ in3;
  assign out = stage_two;
endmodule
