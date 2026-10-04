module RefModule (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  logic and_acc;
  logic or_acc;
  logic xor_acc;
  integer idx;

  always_comb begin
    and_acc = 1'b1;
    or_acc = 1'b0;
    xor_acc = 1'b0;
    for (idx = 0; idx < 100; idx = idx + 1) begin
      and_acc = and_acc & in[idx];
      or_acc = or_acc | in[idx];
      xor_acc = xor_acc ^ in[idx];
    end
  end

  assign out_and = and_acc;
  assign out_or = or_acc;
  assign out_xor = xor_acc;

endmodule
