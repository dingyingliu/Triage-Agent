module RefModule (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  logic dir;
  logic dir_nxt;

  always @(*) begin
    case (dir)
      1'b0: dir_nxt = bump_left ? 1'b1 : 1'b0;
      1'b1: dir_nxt = bump_right ? 1'b0 : 1'b1;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      dir <= 1'b0;
    else
      dir <= dir_nxt;
  end

  assign walk_left = ~dir;
  assign walk_right = dir;

endmodule
