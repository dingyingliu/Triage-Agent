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

  localparam L = 3'b100, R = 3'b010, FL = 3'b001, FR = 3'b000;
  reg [2:0] cur, nxt;

  always_comb begin
    case (cur)
      L: nxt = ground ? (bump_left ? R : L) : FL;
      R: nxt = ground ? (bump_right ? L : R) : FR;
      FL: nxt = ground ? L : FL;
      FR: nxt = ground ? R : FR;
      default: nxt = L;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= L;
    else
      cur <= nxt;
  end

  assign walk_left = (cur == L);
  assign walk_right = (cur == R);
  assign aaah = (cur == FL) || (cur == FR);

endmodule
