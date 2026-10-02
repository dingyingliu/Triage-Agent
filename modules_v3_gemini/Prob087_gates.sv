module RefModule (
  input a,
  input b,
  output logic out_and,
  output logic out_or,
  output logic out_xor,
  output logic out_nand,
  output logic out_nor,
  output logic out_xnor,
  output logic out_anotb
);

  always_comb begin
    case ({a, b})
      2'b00: {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = 7'b0001110;
      2'b01: {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = 7'b0111000;
      2'b10: {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = 7'b0111001;
      2'b11: {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = 7'b1100010;
    endcase
  end

endmodule
