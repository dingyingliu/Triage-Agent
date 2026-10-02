module RefModule (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output walk_left,
  output walk_right,
  output aaah
);

  typedef enum logic [1:0] {
    S_WALK_L = 2'b00,
    S_WALK_R = 2'b01,
    S_FALL_L = 2'b10,
    S_FALL_R = 2'b11
  } state_t;

  state_t current_state;

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      current_state <= S_WALK_L;
    end else begin
      unique case (current_state)
        S_WALK_L: current_state <= (~ground) ? S_FALL_L : (bump_left ? S_WALK_R : S_WALK_L);
        S_WALK_R: current_state <= (~ground) ? S_FALL_R : (bump_right ? S_WALK_L : S_WALK_R);
        S_FALL_L: current_state <= ground ? S_WALK_L : S_FALL_L;
        S_FALL_R: current_state <= ground ? S_WALK_R : S_FALL_R;
      endcase
    end
  end

  assign walk_left  = (current_state == S_WALK_L);
  assign walk_right = (current_state == S_WALK_R);
  assign aaah       = current_state[1];

endmodule
