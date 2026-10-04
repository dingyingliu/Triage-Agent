module RefModule (
  input x3,
  input x2,
  input x1,
  output f
);

  logic f_comb;
  always_comb begin
    case ({x3, x2, x1})
      3'b010: f_comb = 1'b1;
      3'b011: f_comb = 1'b1;
      3'b101: f_comb = 1'b1;
      3'b111: f_comb = 1'b1;
      default: f_comb = 1'b0;
    endcase
  end

  assign f = f_comb;

endmodule
