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
    S_WL    = 3'b000,
    S_WR    = 3'b001,
    S_DIG_L = 3'b010,
    S_DIG_R = 3'b011,
    S_FALL_L= 3'b100,
    S_FALL_R= 3'b101
  } state_t;

  state_t current_state, nxt_state;

  always_comb begin
    nxt_state = current_state;
    unique case (current_state)
      S_WL: begin
        if (!ground)
          nxt_state = S_FALL_L;
        else if (dig)
          nxt_state = S_DIG_L;
        else if (bump_left)
          nxt_state = S_WR;
      end

      S_WR: begin
        if (!ground)
          nxt_state = S_FALL_R;
        else if (dig)
          nxt_state = S_DIG_R;
        else if (bump_right)
          nxt_state = S_WL;
      end

      S_DIG_L: begin
        if (!ground)
          nxt_state = S_FALL_L;
      end

      S_DIG_R: begin
        if (!ground)
          nxt_state = S_FALL_R;
      end

      S_FALL_L: begin
        if (ground)
          nxt_state = S_WL;
      end

      S_FALL_R: begin
        if (ground)
          nxt_state = S_WR;
      end

      default: nxt_state = S_WL;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      current_state <= S_WL;
    else
      current_state <= nxt_state;
  end

  assign walk_left  = (current_state == S_WL);
  assign walk_right = (current_state == S_WR);
  assign digging    = (current_state == S_DIG_L) || (current_state == S_DIG_R);
  assign aaah       = (current_state == S_FALL_L) || (current_state == S_FALL_R);

endmodule
