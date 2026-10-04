module RefModule (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  localparam GOING_L = 1'b0;
  localparam GOING_R = 1'b1;

  logic heading;
  logic heading_nxt;

  always_comb begin
    case (heading)
      GOING_L: heading_nxt = bump_left ? GOING_R : GOING_L;
      default: heading_nxt = bump_right ? GOING_L : GOING_R;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      heading <= GOING_L;
    else
      heading <= heading_nxt;
  end

  assign walk_left = ~heading;
  assign walk_right = heading;

endmodule
