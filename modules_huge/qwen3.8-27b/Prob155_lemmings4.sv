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

  localparam [2:0] S_WALK_L = 3'd0;
  localparam [2:0] S_WALK_R = 3'd1;
  localparam [2:0] S_FALL_L = 3'd2;
  localparam [2:0] S_FALL_R = 3'd3;
  localparam [2:0] S_DIG_L  = 3'd4;
  localparam [2:0] S_DIG_R  = 3'd5;
  localparam [2:0] S_DEAD   = 3'd6;

  reg [2:0] cur;
  reg [2:0] nxt;
  reg [4:0] fc;

  always_comb begin
    case (cur)
      S_WALK_L: begin
        if (!ground)
          nxt = S_FALL_L;
        else if (dig)
          nxt = S_DIG_L;
        else if (bump_left)
          nxt = S_WALK_R;
        else
          nxt = S_WALK_L;
      end
      S_WALK_R: begin
        if (!ground)
          nxt = S_FALL_R;
        else if (dig)
          nxt = S_DIG_R;
        else if (bump_right)
          nxt = S_WALK_L;
        else
          nxt = S_WALK_R;
      end
      S_FALL_L: begin
        if (ground)
          nxt = (fc >= 5'd20) ? S_DEAD : S_WALK_L;
        else
          nxt = S_FALL_L;
      end
      S_FALL_R: begin
        if (ground)
          nxt = (fc >= 5'd20) ? S_DEAD : S_WALK_R;
        else
          nxt = S_FALL_R;
      end
      S_DIG_L: begin
        if (ground)
          nxt = S_DIG_L;
        else
          nxt = S_FALL_L;
      end
      S_DIG_R: begin
        if (ground)
          nxt = S_DIG_R;
        else
          nxt = S_FALL_R;
      end
      S_DEAD: begin
        nxt = S_DEAD;
      end
      default: begin
        nxt = S_WALK_L;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S_WALK_L;
    else
      cur <= nxt;
  end

  always @(posedge clk) begin
    if (cur == S_FALL_L || cur == S_FALL_R) begin
      if (fc < 5'd20)
        fc <= fc + 5'd1;
    end
    else
      fc <= 5'd0;
  end

  assign walk_left  = (cur == S_WALK_L);
  assign walk_right = (cur == S_WALK_R);
  assign aaah       = (cur == S_FALL_L) || (cur == S_FALL_R);
  assign digging    = (cur == S_DIG_L) || (cur == S_DIG_R);

endmodule
