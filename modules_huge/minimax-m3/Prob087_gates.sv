module RefModule (
  input  a,
  input  b,
  output out_and,
  output out_or,
  output out_xor,
  output out_nand,
  output out_nor,
  output out_xnor,
  output out_anotb
);

  wire [1:0] ab;
  assign ab = {a, b};

  reg and_r, or_r, xor_r, nand_r, nor_r, xnor_r, anotb_r;

  always @* begin
    case (ab)
      2'b00: begin
        and_r   = 1'b0;
        or_r    = 1'b0;
        xor_r   = 1'b0;
        nand_r  = 1'b1;
        nor_r   = 1'b1;
        xnor_r  = 1'b1;
        anotb_r = 1'b0;
      end
      2'b01: begin
        and_r   = 1'b0;
        or_r    = 1'b1;
        xor_r   = 1'b1;
        nand_r  = 1'b1;
        nor_r   = 1'b0;
        xnor_r  = 1'b0;
        anotb_r = 1'b0;
      end
      2'b10: begin
        and_r   = 1'b0;
        or_r    = 1'b1;
        xor_r   = 1'b1;
        nand_r  = 1'b1;
        nor_r   = 1'b0;
        xnor_r  = 1'b0;
        anotb_r = 1'b1;
      end
      2'b11: begin
        and_r   = 1'b1;
        or_r    = 1'b1;
        xor_r   = 1'b0;
        nand_r  = 1'b0;
        nor_r   = 1'b0;
        xnor_r  = 1'b1;
        anotb_r = 1'b0;
      end
    endcase
  end

  assign out_and   = and_r;
  assign out_or    = or_r;
  assign out_xor   = xor_r;
  assign out_nand  = nand_r;
  assign out_nor   = nor_r;
  assign out_xnor  = xnor_r;
  assign out_anotb = anotb_r;

endmodule
