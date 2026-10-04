module RefModule (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  localparam LEFT = 1'b0;
  localparam RIGHT = 1'b1;

  wire go_left;
  wire go_right;

  assign go_left  = bump_left  ? RIGHT : LEFT;
  assign go_right = bump_right ? LEFT  : RIGHT;

  reg pos;

  always @(posedge clk or posedge areset) begin
    if (areset)
      pos <= LEFT;
    else
      pos <= (pos == LEFT) ? go_left : go_right;
  end

  assign walk_left  = (pos == LEFT);
  assign walk_right = (pos == RIGHT);

endmodule
