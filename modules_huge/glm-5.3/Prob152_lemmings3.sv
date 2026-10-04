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

  localparam M_WALK = 2'd0, M_FALL = 2'd1, M_DIG = 2'd2;
  localparam D_LEFT = 1'b0, D_RIGHT = 1'b1;

  reg [1:0] mode_q, mode_d;
  reg dir_q, dir_d;

  always_comb begin
    mode_d = mode_q;
    dir_d = dir_q;
    case (mode_q)
      M_WALK: begin
        if (!ground) begin
          mode_d = M_FALL;
          dir_d = dir_q;
        end else if (dig) begin
          mode_d = M_DIG;
          dir_d = dir_q;
        end else begin
          mode_d = M_WALK;
          if (bump_left) dir_d = D_RIGHT;
          else if (bump_right) dir_d = D_LEFT;
          else dir_d = dir_q;
        end
      end
      M_FALL: begin
        dir_d = dir_q;
        mode_d = ground ? M_WALK : M_FALL;
      end
      M_DIG: begin
        dir_d = dir_q;
        mode_d = ground ? M_DIG : M_FALL;
      end
      default: begin
        mode_d = M_WALK;
        dir_d = dir_q;
      end
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) begin
      mode_q <= M_WALK;
      dir_q <= D_LEFT;
    end else begin
      mode_q <= mode_d;
      dir_q <= dir_d;
    end
  end

  assign walk_left = (mode_q == M_WALK) && (dir_q == D_LEFT);
  assign walk_right = (mode_q == M_WALK) && (dir_q == D_RIGHT);
  assign aaah = (mode_q == M_FALL);
  assign digging = (mode_q == M_DIG);

endmodule
