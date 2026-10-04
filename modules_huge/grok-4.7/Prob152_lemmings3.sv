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

  localparam [2:0] S_L = 3'd1, S_R = 3'd2, S_FL = 3'd3, S_FR = 3'd4, S_DL = 3'd5, S_DR = 3'd6;
  reg [2:0] cur, nxt;

  always @(*) begin
    nxt = cur;
    case (cur)
      S_L: begin
        if (!ground) nxt = S_FL;
        else if (dig) nxt = S_DL;
        else if (bump_left) nxt = S_R;
        else nxt = S_L;
      end
      S_R: begin
        if (!ground) nxt = S_FR;
        else if (dig) nxt = S_DR;
        else if (bump_right) nxt = S_L;
        else nxt = S_R;
      end
      S_FL: nxt = ground ? S_L : S_FL;
      S_FR: nxt = ground ? S_R : S_FR;
      S_DL: nxt = ground ? S_DL : S_FL;
      S_DR: nxt = ground ? S_DR : S_FR;
      default: nxt = S_L;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S_L;
    else
      cur <= nxt;
  end

  assign walk_left = (cur == S_L);
  assign walk_right = (cur == S_R);
  assign aaah = (cur == S_FL) | (cur == S_FR);
  assign digging = (cur == S_DL) | (cur == S_DR);

endmodule
