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

  localparam S_WALK_L = 3'd0, S_WALK_R = 3'd1, S_FALL_L = 3'd2,
             S_FALL_R = 3'd3, S_DIG_L = 3'd4, S_DIG_R = 3'd5,
             S_SPLAT = 3'd6;

  logic [2:0] cur_state, nxt_state;
  logic [4:0] air_time;

  always_comb begin
    nxt_state = cur_state;
    case (cur_state)
      S_WALK_L: begin
        if (!ground) nxt_state = S_FALL_L;
        else if (dig) nxt_state = S_DIG_L;
        else if (bump_left) nxt_state = S_WALK_R;
      end
      S_WALK_R: begin
        if (!ground) nxt_state = S_FALL_R;
        else if (dig) nxt_state = S_DIG_R;
        else if (bump_right) nxt_state = S_WALK_L;
      end
      S_FALL_L: begin
        if (ground) nxt_state = (air_time >= 5'd20) ? S_SPLAT : S_WALK_L;
      end
      S_FALL_R: begin
        if (ground) nxt_state = (air_time >= 5'd20) ? S_SPLAT : S_WALK_R;
      end
      S_DIG_L: begin
        if (!ground) nxt_state = S_FALL_L;
      end
      S_DIG_R: begin
        if (!ground) nxt_state = S_FALL_R;
      end
      S_SPLAT: nxt_state = S_SPLAT;
      default: nxt_state = S_WALK_L;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      cur_state <= S_WALK_L;
      air_time <= 5'd0;
    end else begin
      cur_state <= nxt_state;
      if (cur_state == S_FALL_L || cur_state == S_FALL_R) begin
        if (air_time < 5'd20) air_time <= air_time + 5'd1;
      end else begin
        air_time <= 5'd0;
      end
    end
  end

  assign walk_left = (cur_state == S_WALK_L);
  assign walk_right = (cur_state == S_WALK_R);
  assign aaah = (cur_state == S_FALL_L) || (cur_state == S_FALL_R);
  assign digging = (cur_state == S_DIG_L) || (cur_state == S_DIG_R);

endmodule
