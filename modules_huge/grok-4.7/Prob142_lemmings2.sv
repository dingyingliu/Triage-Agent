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

  reg facing_r;
  reg dropping;

  wire collide = facing_r ? bump_right : bump_left;

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      facing_r <= 1'b0;
      dropping <= 1'b0;
    end else if (!ground) begin
      dropping <= 1'b1;
    end else if (dropping) begin
      dropping <= 1'b0;
    end else if (collide) begin
      facing_r <= ~facing_r;
    end
  end

  assign walk_left = ~dropping & ~facing_r;
  assign walk_right = ~dropping & facing_r;
  assign aaah = dropping;

endmodule
