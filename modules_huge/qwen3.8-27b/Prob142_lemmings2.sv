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

  localparam [1:0] S_L = 2'b00;
  localparam [1:0] S_R = 2'b01;
  localparam [1:0] S_FL = 2'b10;
  localparam [1:0] S_FR = 2'b11;

  reg [1:0] cur;
  reg [1:0] nxt;

  always_comb begin
    case (cur)
      S_L:  nxt = ground ? (bump_left ? S_R : S_L) : S_FL;
      S_R:  nxt = ground ? (bump_right ? S_L : S_R) : S_FR;
      S_FL: nxt = ground ? S_L : S_FL;
      S_FR: nxt = ground ? S_R : S_FR;
      default: nxt = S_L;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S_L;
    else
      cur <= nxt;
  end

  assign walk_left  = (cur == S_L);
  assign walk_right = (cur == S_R);
  assign aaah       = (cur == S_FL) | (cur == S_FR);

endmodule
