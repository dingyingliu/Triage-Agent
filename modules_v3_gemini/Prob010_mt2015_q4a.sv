module RefModule (
  input x,
  input y,
  output z
);

  logic res;

  always_comb begin
    unique case ({x, y})
      2'b10:   res = 1'b1;
      default: res = 1'b0;
    endcase
  end

  assign z = res;

endmodule
