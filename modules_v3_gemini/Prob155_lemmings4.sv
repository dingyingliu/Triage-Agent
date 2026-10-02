module RefModule (
  input  clk,
  input  areset,
  input  bump_left,
  input  bump_right,
  input  ground,
  input  dig,
  output walk_left,
  output walk_right,
  output aaah,
  output digging
);

  localparam [2:0]
    ST_WALK_L = 3'd0,
    ST_WALK_R = 3'd1,
    ST_FALL_L = 3'd2,
    ST_FALL_R = 3'd3,
    ST_DIG_L  = 3'd4,
    ST_DIG_R  = 3'd5,
    ST_DEAD   = 3'd6;

  reg [2:0] cur_state, nxt_state;
  reg [4:0] fall_cnt;

  always @(*) begin
    case (cur_state)
      ST_WALK_L: begin
        if (!ground)
          nxt_state = ST_FALL_L;
        else if (dig)
          nxt_state = ST_DIG_L;
        else if (bump_left)
          nxt_state = ST_WALK_R;
        else
          nxt_state = ST_WALK_L;
      end

      ST_WALK_R: begin
        if (!ground)
          nxt_state = ST_FALL_R;
        else if (dig)
          nxt_state = ST_DIG_R;
        else if (bump_right)
          nxt_state = ST_WALK_L;
        else
          nxt_state = ST_WALK_R;
      end

      ST_FALL_L: begin
        if (!ground)
          nxt_state = ST_FALL_L;
        else if (fall_cnt >= 5'd20)
          nxt_state = ST_DEAD;
        else
          nxt_state = ST_WALK_L;
      end

      ST_FALL_R: begin
        if (!ground)
          nxt_state = ST_FALL_R;
        else if (fall_cnt >= 5'd20)
          nxt_state = ST_DEAD;
        else
          nxt_state = ST_WALK_R;
      end

      ST_DIG_L: begin
        nxt_state = ground ? ST_DIG_L : ST_FALL_L;
      end

      ST_DIG_R: begin
        nxt_state = ground ? ST_DIG_R : ST_FALL_R;
      end

      ST_DEAD: begin
        nxt_state = ST_DEAD;
      end

      default: begin
        nxt_state = ST_WALK_L;
      end
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur_state <= ST_WALK_L;
    else
      cur_state <= nxt_state;
  end

  always @(posedge clk) begin
    if (cur_state == ST_FALL_L || cur_state == ST_FALL_R) begin
      if (fall_cnt < 5'd20)
        fall_cnt <= fall_cnt + 5'd1;
    end else begin
      fall_cnt <= 5'd0;
    end
  end

  assign walk_left  = (cur_state == ST_WALK_L);
  assign walk_right = (cur_state == ST_WALK_R);
  assign aaah       = (cur_state == ST_FALL_L) || (cur_state == ST_FALL_R);
  assign digging    = (cur_state == ST_DIG_L)  || (cur_state == ST_DIG_R);

endmodule
