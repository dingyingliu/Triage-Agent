module RefModule (
  input  logic clk,
  input  logic areset,
  input  logic bump_left,
  input  logic bump_right,
  output logic walk_left,
  output logic walk_right
);

  typedef enum logic { LEFT = 1'b0, RIGHT = 1'b1 } state_t;
  state_t state, nxt_state;

  always_comb begin
    nxt_state = state;
    unique case (state)
      LEFT  : if (bump_left)  nxt_state = RIGHT;
      RIGHT : if (bump_right) nxt_state = LEFT;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      state <= LEFT;
    else
      state <= nxt_state;
  end

  assign walk_left  = (state == LEFT);
  assign walk_right = (state == RIGHT);

endmodule
