module RefModule (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  input dig,
  output walk_left,
  output walk_right,
  output aaah,
  output digging
);

  localparam LEFT  = 3'd0;
  localparam RIGHT = 3'd1;
  localparam FALL_L = 3'd2;
  localparam FALL_R = 3'd3;
  localparam DIG_L  = 3'd4;
  localparam DIG_R  = 3'd5;

  reg [2:0] cur;
  reg [2:0] nxt;

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= LEFT;
    else
      cur <= nxt;
  end

  always @* begin
    case (cur)
      LEFT: begin
        if (!ground)
          nxt = FALL_L;
        else if (dig)
          nxt = DIG_L;
        else if (bump_left)
          nxt = RIGHT;
        else
          nxt = LEFT;
      end
      RIGHT: begin
        if (!ground)
          nxt = FALL_R;
        else if (dig)
          nxt = DIG_R;
        else if (bump_right)
          nxt = LEFT;
        else
          nxt = RIGHT;
      end
      FALL_L: nxt = ground ? LEFT  : FALL_L;
      FALL_R: nxt = ground ? RIGHT : FALL_R;
      DIG_L:  nxt = ground ? DIG_L  : FALL_L;
      DIG_R:  nxt = ground ? DIG_R  : FALL_R;
      default: nxt = LEFT;
    endcase
  end

  wire falling = (cur == FALL_L) | (cur == FALL_R);
  wire digging_w = (cur == DIG_L) | (cur == DIG_R);

  assign walk_left  = (cur == LEFT);
  assign walk_right = (cur == RIGHT);
  assign aaah       = falling;
  assign digging    = digging_w;

endmodule
