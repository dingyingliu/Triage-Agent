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

  localparam S_L = 3'd0, S_R = 3'd1, S_FL = 3'd2,
             S_FR = 3'd3, S_DL = 3'd4, S_DR = 3'd5, S_X = 3'd6;

  reg [2:0] cur, nxt;
  reg [4:0] cnt;

  always_comb begin
    nxt = cur;
    case (cur)
      S_L: begin
        if (!ground) nxt = S_FL;
        else if (dig) nxt = S_DL;
        else if (bump_left) nxt = S_R;
      end
      S_R: begin
        if (!ground) nxt = S_FR;
        else if (dig) nxt = S_DR;
        else if (bump_right) nxt = S_L;
      end
      S_FL: nxt = ground ? ((cnt >= 5'd20) ? S_X : S_L) : S_FL;
      S_FR: nxt = ground ? ((cnt >= 5'd20) ? S_X : S_R) : S_FR;
      S_DL: nxt = ground ? S_DL : S_FL;
      S_DR: nxt = ground ? S_DR : S_FR;
      S_X: nxt = S_X;
      default: nxt = cur;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset) cur <= S_L;
    else cur <= nxt;
  end

  always_ff @(posedge clk) begin
    if ((cur == S_FL) || (cur == S_FR)) begin
      if (cnt != 5'd20) cnt <= cnt + 1'b1;
    end else begin
      cnt <= 5'd0;
    end
  end

  assign walk_left = (cur == S_L);
  assign walk_right = (cur == S_R);
  assign aaah = (cur == S_FL) || (cur == S_FR);
  assign digging = (cur == S_DL) || (cur == S_DR);

endmodule
