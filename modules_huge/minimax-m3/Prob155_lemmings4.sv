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

  localparam [2:0] S_WL    = 3'd0,
                   S_WR    = 3'd1,
                   S_FL    = 3'd2,
                   S_FR    = 3'd3,
                   S_DG_L  = 3'd4,
                   S_DG_R  = 3'd5,
                   S_DONE  = 3'd6;

  reg [2:0] cur, nxt;
  reg [4:0] cnt;

  wire falling_now = (cur == S_FL) || (cur == S_FR);

  always @* begin
    case (cur)
      S_WL: nxt = (!ground)        ? S_FL   :
                  (dig)            ? S_DG_L :
                  (bump_left)      ? S_WR   :
                                     S_WL;
      S_WR: nxt = (!ground)        ? S_FR   :
                  (dig)            ? S_DG_R :
                  (bump_right)     ? S_WL   :
                                     S_WR;
      S_FL: nxt = ground ? ((cnt >= 5'd20) ? S_DONE : S_WL) : S_FL;
      S_FR: nxt = ground ? ((cnt >= 5'd20) ? S_DONE : S_WR) : S_FR;
      S_DG_L: nxt = ground ? S_DG_L : S_FL;
      S_DG_R: nxt = ground ? S_DG_R : S_FR;
      default: nxt = S_DONE;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) cur <= S_WL;
    else        cur <= nxt;
  end

  always @(posedge clk) begin
    if (falling_now) begin
      if (cnt < 5'd20) cnt <= cnt + 5'd1;
    end else begin
      cnt <= 5'd0;
    end
  end

  assign walk_left  = (cur == S_WL);
  assign walk_right = (cur == S_WR);
  assign aaah       = falling_now;
  assign digging    = (cur == S_DG_L) || (cur == S_DG_R);

endmodule
