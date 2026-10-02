module RefModule (
  input x3,
  input x2,
  input x1,
  output logic f
);

  always_comb begin
    case ({x3, x2, x1})
      3'b010, 3'b011, 3'b101, 3'b111: f = 1'b1;
      default: f = 1'b0;
    endcase
  end

endmodule
