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

  logic [1:0] st, nxt;

  always_comb begin
    if (st == 2'b00)
      nxt = ground ? (bump_left ? 2'b01 : 2'b00) : 2'b10;
    else if (st == 2'b01)
      nxt = ground ? (bump_right ? 2'b00 : 2'b01) : 2'b11;
    else if (st == 2'b10)
      nxt = ground ? 2'b00 : 2'b10;
    else
      nxt = ground ? 2'b01 : 2'b11;
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      st <= 2'b00;
    else
      st <= nxt;
  end

  assign walk_left = (st == 2'b00);
  assign walk_right = (st == 2'b01);
  assign aaah = st[1];

endmodule
