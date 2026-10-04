module RefModule (
  input [2:0] in,
  output [1:0] out
);

  wire [1:0] sum;
  assign sum = {1'b0, in[0]} + {1'b0, in[1]} + {1'b0, in[2]};
  assign out = sum;

endmodule
