module RefModule (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  wire nand_ab;
  wire nor_ab;

  assign nand_ab = ~(a & b);
  assign nor_ab  = ~(a | b);

  assign out_assign = ~(nand_ab);

  always @(*) begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule
