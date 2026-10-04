module RefModule (
  input  clk,
  input  areset,
  input  bump_left,
  input  bump_right,
  output walk_left,
  output walk_right
);

  reg  dir;
  wire turn;

  assign turn = (dir & bump_right) | (~dir & bump_left);

  always @(posedge clk or posedge areset) begin
    if (areset)
      dir <= 1'b0;
    else
      dir <= dir ^ turn;
  end

  assign walk_left  = ~dir;
  assign walk_right =  dir;

endmodule
