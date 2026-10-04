module RefModule (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  wire both_high;
  assign both_high = a & b;
  assign out_assign = both_high;

  always @(*) begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule
