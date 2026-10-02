module RefModule (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = (a && b) ? 1'b1 : 1'b0;

  always @(a or b) begin
    case ({a, b})
      2'b11:   out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule
