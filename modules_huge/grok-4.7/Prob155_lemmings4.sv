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

  localparam [2:0] LEFT = 3'd1, RIGHT = 3'd2, FALL_L = 3'd3, FALL_R = 3'd4,
                   DIG_L = 3'd5, DIG_R = 3'd6, SPLAT = 3'd7;

  reg [2:0] mode, mode_n;
  reg [4:0] airtime;

  always_comb begin
    case (mode)
      LEFT: begin
        if (!ground) mode_n = FALL_L;
        else if (dig) mode_n = DIG_L;
        else if (bump_left) mode_n = RIGHT;
        else mode_n = LEFT;
      end
      RIGHT: begin
        if (!ground) mode_n = FALL_R;
        else if (dig) mode_n = DIG_R;
        else if (bump_right) mode_n = LEFT;
        else mode_n = RIGHT;
      end
      FALL_L: mode_n = ground ? ((airtime >= 5'd20) ? SPLAT : LEFT) : FALL_L;
      FALL_R: mode_n = ground ? ((airtime >= 5'd20) ? SPLAT : RIGHT) : FALL_R;
      DIG_L: mode_n = ground ? DIG_L : FALL_L;
      DIG_R: mode_n = ground ? DIG_R : FALL_R;
      SPLAT: mode_n = SPLAT;
      default: mode_n = mode;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      mode <= LEFT;
    else
      mode <= mode_n;
  end

  always @(posedge clk) begin
    if ((mode == FALL_L) || (mode == FALL_R)) begin
      if (airtime < 5'd20)
        airtime <= airtime + 5'd1;
    end else
      airtime <= 5'd0;
  end

  assign walk_left = (mode == LEFT);
  assign walk_right = (mode == RIGHT);
  assign aaah = (mode == FALL_L) || (mode == FALL_R);
  assign digging = (mode == DIG_L) || (mode == DIG_R);

endmodule
