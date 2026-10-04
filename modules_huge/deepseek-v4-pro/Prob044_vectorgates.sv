module RefModule (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  wire [2:0] bitwise_result;
  wire       logical_result;
  wire [5:0] inverted_concat;

  assign bitwise_result = a | b;
  assign logical_result = (a != 3'b000) || (b != 3'b000);
  assign inverted_concat = {~b, ~a};

  assign out_or_bitwise = bitwise_result;
  assign out_or_logical = logical_result;
  assign out_not        = inverted_concat;

endmodule
