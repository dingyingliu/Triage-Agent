module RefModule (
  input  x,
  input  y,
  output z
);

  logic result_val;

  always_comb begin
    case ({x, y})
      2'b10:   result_val = 1'b1;
      default: result_val = 1'b0;
    endcase
  end

  assign z = result_val;

endmodule
