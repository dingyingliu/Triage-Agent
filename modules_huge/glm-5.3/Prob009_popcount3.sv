module RefModule (
  input [2:0] in,
  output [1:0] out
);

  wire [1:0] a = {1'b0, in[2]};
  wire [1:0] b = {1'b0, in[1]};
  wire [1:0] c = {1'b0, in[0]};

  assign out = a + b + c;

endmodule
