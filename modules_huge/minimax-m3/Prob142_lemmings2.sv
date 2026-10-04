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

  localparam WL = 2'd0;
  localparam WR = 2'd1;
  localparam FALLL = 2'd2;
  localparam FALLR = 2'd3;

  reg [1:0] cur;
  reg [1:0] nxt;

  always_comb begin
    case (cur)
      WL:    nxt = ground ? (bump_left ? WR : WL) : FALLL;
      WR:    nxt = ground ? (bump_right ? WL : WR) : FALLR;
      FALLL: nxt = ground ? WL : FALLL;
      FALLR: nxt = ground ? WR : FALLR;
      default: nxt = WL;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) cur <= WL;
    else cur <= nxt;
  end

  assign walk_left  = (cur == WL);
  assign walk_right = (cur == WR);
  assign aaah       = (cur == FALLL) || (cur == FALLR);

endmodule
