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

  typedef enum logic [2:0] {
    ST_WALK_L,
    ST_WALK_R,
    ST_FALL_L,
    ST_FALL_R,
    ST_DIG_L,
    ST_DIG_R
  } state_t;

  state_t current_state, next_state;

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      current_state <= ST_WALK_L;
    end else begin
      current_state <= next_state;
    end
  end

  always_comb begin
    next_state = current_state;
    case (current_state)
      ST_WALK_L: begin
        if (~ground) next_state = ST_FALL_L;
        else if (dig) next_state = ST_DIG_L;
        else if (bump_left) next_state = ST_WALK_R;
      end
      ST_WALK_R: begin
        if (~ground) next_state = ST_FALL_R;
        else if (dig) next_state = ST_DIG_R;
        else if (bump_right) next_state = ST_WALK_L;
      end
      ST_FALL_L: begin
        if (ground) next_state = ST_WALK_L;
      end
      ST_FALL_R: begin
        if (ground) next_state = ST_WALK_R;
      end
      ST_DIG_L: begin
        if (~ground) next_state = ST_FALL_L;
      end
      ST_DIG_R: begin
        if (~ground) next_state = ST_FALL_R;
      end
      default: next_state = ST_WALK_L;
    endcase
  end

  assign walk_left  = (current_state == ST_WALK_L);
  assign walk_right = (current_state == ST_WALK_R);
  assign aaah       = (current_state == ST_FALL_L) | (current_state == ST_FALL_R);
  assign digging    = (current_state == ST_DIG_L) | (current_state == ST_DIG_R);

endmodule
