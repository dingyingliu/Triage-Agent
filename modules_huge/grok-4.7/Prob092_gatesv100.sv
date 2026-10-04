module RefModule (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  logic [99:0] left_pair;
  logic [99:0] right_pair;
  logic [99:0] wrap_left;

  assign left_pair  = {1'b0, in[98:0] & in[99:1]};
  assign right_pair = {in[98:0] | in[99:1], 1'b0};
  assign wrap_left  = {in[0], in[99:1]};

  assign out_both      = left_pair;
  assign out_any       = right_pair;
  assign out_different = in ^ wrap_left;

endmodule
