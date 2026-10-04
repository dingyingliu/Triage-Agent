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
      4'b0000: y = 1'b1;
      4'b0100: y = 1'b1;
      4'b1000: y = 1'b1;
      4'b0001: y = 1'b1;
      4'b1001: y = 1'b1;
      4'b0111: y = 1'b1;
      4'b1111: y = 1'b1;
      4'b1011: y = 1'b1;
      4'b0010: y = 1'b1;
      4'b0110: y = 1'b1;
      default: y = 1'b0;
    endcase
  end

  assign out = y;

endmodule
