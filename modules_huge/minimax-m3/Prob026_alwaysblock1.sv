module RefModule (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  wire and_result;
  wire a_inv;
  wire b_inv;

  assign a_inv = ~a;
  assign b_inv = ~b;
  assign and_result = ~(a_inv | b_inv);
  assign out_assign = and_result;

  always @(*) begin
    case ({a, b})
      2'b00: out_alwaysblock = 1'b0;
      2'b01: out_alwaysblock = 1'b0;
      2'b10: out_alwaysblock = 1'b0;
      2'b11: out_alwaysblock = 1'b1;
    endcase
  end

endmodule
