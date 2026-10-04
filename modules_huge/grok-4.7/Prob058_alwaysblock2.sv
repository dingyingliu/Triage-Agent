module RefModule (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  wire diff;
  assign diff = (a & ~b) | (~a & b);
  assign out_assign = diff;

  always @(*) begin
    case ({a, b})
      2'b00: out_always_comb = 1'b0;
      2'b01: out_always_comb = 1'b1;
      2'b10: out_always_comb = 1'b1;
      default: out_always_comb = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    out_always_ff <= diff;
  end

endmodule
