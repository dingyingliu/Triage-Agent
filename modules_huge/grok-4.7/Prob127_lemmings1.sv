module RefModule (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  reg going_right;

  always @(posedge clk or posedge areset) begin
    if (areset)
      going_right <= 1'b0;
    else if (going_right)
      going_right <= bump_right ? 1'b0 : 1'b1;
    else
      going_right <= bump_left ? 1'b1 : 1'b0;
  end

  assign walk_left = ~going_right;
  assign walk_right = going_right;

endmodule
