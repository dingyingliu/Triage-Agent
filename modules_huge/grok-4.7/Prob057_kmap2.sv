module RefModule (
  input a,
  input b,
  input c,
  input d,
  output out
);
  logic y;
  always_comb begin
    case ({a, b, c, d})
      4'b0000, 4'b0001, 4'b0010, 4'b0100, 4'b0110,
      4'b0111, 4'b1000, 4'b1001, 4'b1011, 4'b1111: y = 1'b1;
      default: y = 1'b0;
    endcase
  end
  assign out = y;
endmodule
