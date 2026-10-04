module RefModule (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  reg is_right;

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      is_right <= 1'b0;
    end else begin
      if (is_right) begin
        is_right <= bump_right ? 1'b0 : 1'b1;
      end else begin
        is_right <= bump_left ? 1'b1 : 1'b0;
      end
    end
  end

  assign walk_left = ~is_right;
  assign walk_right = is_right;

endmodule
