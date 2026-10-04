module RefModule (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  logic [99:0] sig;
  logic [99:0] acc_and;
  logic [99:0] acc_or;
  logic [99:0] acc_xor;

  assign sig = in;

  always_comb begin
    acc_and = 1'b1;
    acc_or  = 1'b0;
    acc_xor = 1'b0;
    for (int i = 0; i < 100; i = i + 1) begin
      acc_and = acc_and & sig[i];
      acc_or  = acc_or  | sig[i];
      acc_xor = acc_xor ^ sig[i];
    end
  end

  assign out_and = acc_and;
  assign out_or  = acc_or;
  assign out_xor = acc_xor;

endmodule
