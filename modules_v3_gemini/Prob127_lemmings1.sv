module RefModule (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  logic dir_right;

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      dir_right <= 1'b0;
    end else begin
      dir_right <= dir_right ? ~bump_right : bump_left;
    end
  end

  assign walk_left  = ~dir_right;
  assign walk_right = dir_right;

endmodule
