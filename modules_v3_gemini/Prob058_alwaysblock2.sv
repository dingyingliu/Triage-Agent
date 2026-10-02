module RefModule (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire xor_val = (a != b);

  assign out_assign = xor_val;

  always_comb begin
    unique case ({a, b})
      2'b01, 2'b10: out_always_comb = 1'b1;
      default:      out_always_comb = 1'b0;
    endcase
  end

  always_ff @(posedge clk) begin
    out_always_ff <= xor_val;
  end

endmodule
