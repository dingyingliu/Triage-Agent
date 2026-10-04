module RefModule (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  wire [2:0] x = a | b;
  wire [2:0] y = ~a;
  wire [2:0] z = ~b;

  assign out_or_bitwise = x;
  assign out_or_logical = (x != 3'b000);
  assign out_not = {z, y};

endmodule
