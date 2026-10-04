module RefModule (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  reg dir;
  wire nxt;

  assign nxt = dir ? (bump_right ? 1'b0 : 1'b1)
                   : (bump_left  ? 1'b1 : 1'b0);

  always @(posedge clk or posedge areset) begin
    if (areset)
      dir <= 1'b0;
    else
      dir <= nxt;
  end

  assign walk_left  = ~dir;
  assign walk_right =  dir;

endmodule
