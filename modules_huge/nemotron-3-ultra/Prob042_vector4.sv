module RefModule (
  input  logic [7:0]  in,
  output logic [31:0] out
);

  logic sign_bit;
  logic [23:0] extension;

  assign sign_bit = in[7];
  assign extension = {24{sign_bit}};
  assign out = {extension, in};

endmodule
