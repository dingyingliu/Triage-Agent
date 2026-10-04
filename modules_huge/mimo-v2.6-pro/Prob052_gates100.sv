module RefModule (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  reg [99:0] acc_and;
  reg [99:0] acc_or;
  reg [99:0] acc_xor;

  integer idx;

  always @(*) begin
    acc_and[0] = in[0];
    acc_or[0] = in[0];
    acc_xor[0] = in[0];
    for (idx = 1; idx < 100; idx = idx + 1) begin
      acc_and[idx] = acc_and[idx-1] & in[idx];
      acc_or[idx] = acc_or[idx-1] | in[idx];
      acc_xor[idx] = acc_xor[idx-1] ^ in[idx];
    end
  end

  assign out_and = acc_and[99];
  assign out_or = acc_or[99];
  assign out_xor = acc_xor[99];

endmodule
