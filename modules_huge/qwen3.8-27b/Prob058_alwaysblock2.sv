module RefModule (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire xor_result;
  assign xor_result = a ^ b;
  assign out_assign = xor_result;

  always @(*) begin
    case ({a, b})
      2'b00: out_always_comb = 1'b0;
      2'b01: out_always_comb = 1'b1;
      2'b10: out_always_comb = 1'b1;
      2'b11: out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    case ({a, b})
      2'b00: out_always_ff <= 1'b0;
      2'b01: out_always_ff <= 1'b1;
      2'b10: out_always_ff <= 1'b1;
      2'b11: out_always_ff <= 1'b0;
    endcase
  end

endmodule
