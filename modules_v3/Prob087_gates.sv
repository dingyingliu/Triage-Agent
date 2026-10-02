module RefModule (
  input a,
  input b,
  output out_and,
  output out_or,
  output out_xor,
  output out_nand,
  output out_nor,
  output out_xnor,
  output out_anotb
);

  reg [6:0] r;
  assign {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = r;

  always @* begin
    case ({a, b})
      2'b00: r = 7'b0_0_0_1_1_1_0;
      2'b01: r = 7'b0_1_1_1_0_0_0;
      2'b10: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule
