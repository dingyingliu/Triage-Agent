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

  localparam [2:0] S_WALK_L = 3'd0;
  localparam [2:0] S_WALK_R = 3'd1;
  localparam [2:0] S_DROP_L = 3'd2;
  localparam [2:0] S_DROP_R = 3'd3;
  localparam [2:0] S_TUNN_L = 3'd4;
  localparam [2:0] S_TUNN_R = 3'd5;

  reg [2:0] cur;
  reg [2:0] nxt;

  always_comb begin
    case (cur)
      S_WALK_L: begin
        if (ground == 1'b0)
          nxt = S_DROP_L;
        else if (dig == 1'b1)
          nxt = S_TUNN_L;
        else if (bump_left == 1'b1)
          nxt = S_WALK_R;
        else
          nxt = S_WALK_L;
      end
      S_WALK_R: begin
        if (ground == 1'b0)
          nxt = S_DROP_R;
        else if (dig == 1'b1)
          nxt = S_TUNN_R;
        else if (bump_right == 1'b1)
          nxt = S_WALK_L;
        else
          nxt = S_WALK_R;
      end
      S_DROP_L: begin
        if (ground == 1'b1)
          nxt = S_WALK_L;
        else
          nxt = S_DROP_L;
      end
      S_DROP_R: begin
        if (ground == 1'b1)
          nxt = S_WALK_R;
        else
          nxt = S_DROP_R;
      end
      S_TUNN_L: begin
        if (ground == 1'b1)
          nxt = S_TUNN_L;
        else
          nxt = S_DROP_L;
      end
      S_TUNN_R: begin
        if (ground == 1'b1)
          nxt = S_TUNN_R;
        else
          nxt = S_DROP_R;
      end
      default: nxt = S_WALK_L;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S_WALK_L;
    else
      cur <= nxt;
  end

  assign walk_left  = (cur == S_WALK_L);
  assign walk_right = (cur == S_WALK_R);
  assign aaah       = (cur == S_DROP_L) | (cur == S_DROP_R);
  assign digging    = (cur == S_TUNN_L) | (cur == S_TUNN_R);

endmodule
