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

  localparam STROLL_L = 2'b00;
  localparam STROLL_R = 2'b01;
  localparam PLUMMET_L = 2'b10;
  localparam PLUMMET_R = 2'b11;

  logic [1:0] mode;
  logic [1:0] mode_next;

  always_comb begin
    case (mode)
      STROLL_L: begin
        if (!ground) mode_next = PLUMMET_L;
        else if (bump_left) mode_next = STROLL_R;
        else mode_next = STROLL_L;
      end
      STROLL_R: begin
        if (!ground) mode_next = PLUMMET_R;
        else if (bump_right) mode_next = STROLL_L;
        else mode_next = STROLL_R;
      end
      PLUMMET_L: begin
        if (ground) mode_next = STROLL_L;
        else mode_next = PLUMMET_L;
      end
      PLUMMET_R: begin
        if (ground) mode_next = STROLL_R;
        else mode_next = PLUMMET_R;
      end
      default: mode_next = STROLL_L;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset) mode <= STROLL_L;
    else mode <= mode_next;
  end

  assign walk_left = (mode == STROLL_L);
  assign walk_right = (mode == STROLL_R);
  assign aaah = (mode == PLUMMET_L) || (mode == PLUMMET_R);

endmodule
