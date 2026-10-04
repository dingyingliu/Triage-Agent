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

  localparam S_WALK_L = 3'd0;
  localparam S_WALK_R = 3'd1;
  localparam S_FALL_L = 3'd2;
  localparam S_FALL_R = 3'd3;
  localparam S_DIG_L  = 3'd4;
  localparam S_DIG_R  = 3'd5;

  logic [2:0] cur_state;
  logic [2:0] nxt_state;

  always_comb begin
    nxt_state = cur_state;
    case (cur_state)
      S_WALK_L: begin
        if (ground == 1'b0)
          nxt_state = S_FALL_L;
        else if (dig == 1'b1)
          nxt_state = S_DIG_L;
        else if (bump_left == 1'b1)
          nxt_state = S_WALK_R;
      end
      S_WALK_R: begin
        if (ground == 1'b0)
          nxt_state = S_FALL_R;
        else if (dig == 1'b1)
          nxt_state = S_DIG_R;
        else if (bump_right == 1'b1)
          nxt_state = S_WALK_L;
      end
      S_FALL_L: begin
        if (ground == 1'b1)
          nxt_state = S_WALK_L;
      end
      S_FALL_R: begin
        if (ground == 1'b1)
          nxt_state = S_WALK_R;
      end
      S_DIG_L: begin
        if (ground == 1'b0)
          nxt_state = S_FALL_L;
      end
      S_DIG_R: begin
        if (ground == 1'b0)
          nxt_state = S_FALL_R;
      end
      default: nxt_state = S_WALK_L;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      cur_state <= S_WALK_L;
    else
      cur_state <= nxt_state;
  end

  assign walk_left  = (cur_state == S_WALK_L);
  assign walk_right = (cur_state == S_WALK_R);
  assign aaah       = (cur_state == S_FALL_L) || (cur_state == S_FALL_R);
  assign digging    = (cur_state == S_DIG_L)  || (cur_state == S_DIG_R);

endmodule
