module RefModule (
  input  logic clk,
  input  logic a,
  input  logic b,
  output logic out_assign,
  output logic out_always_comb,
  output logic out_always_ff
);

  logic xor_result;

  assign xor_result = a ^ b;
  assign out_assign = xor_result;

  always_comb begin
    out_always_comb = xor_result;
  end

  always_ff @(posedge clk) begin
    out_always_ff <= xor_result;
  end

endmodule
