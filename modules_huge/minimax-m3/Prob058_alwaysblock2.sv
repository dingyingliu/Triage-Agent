module RefModule (
  input  clk,
  input  a,
  input  b,
  output out_assign,
  output out_always_comb,
  output out_always_ff
);

  wire xor_result;
  assign xor_result = a ^ b;
  assign out_assign  = xor_result;

  reg comb_xor;
  reg flop_q;

  always @* begin
    case ({a, b})
      2'b00: comb_xor = 1'b0;
      2'b01: comb_xor = 1'b1;
      2'b10: comb_xor = 1'b1;
      2'b11: comb_xor = 1'b0;
    endcase
  end

  assign out_always_comb = comb_xor;

  always @(posedge clk) begin
    flop_q <= xor_result;
  end

  assign out_always_ff = flop_q;

endmodule
