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

  typedef enum logic [2:0] {
    ST_W_L = 3'b000,
    ST_W_R = 3'b001,
    ST_F_L = 3'b010,
    ST_F_R = 3'b011,
    ST_D_L = 3'b100,
    ST_D_R = 3'b101,
    ST_SPLAT = 3'b110
  } state_t;

  state_t current_state, next_state;
  logic [4:0] f_cnt;
  logic [4:0] next_f_cnt;

  always_comb begin
    next_state = current_state;
    next_f_cnt = 5'd0;

    case (current_state)
      ST_W_L: begin
        if (!ground) next_state = ST_F_L;
        else if (dig) next_state = ST_D_L;
        else if (bump_left) next_state = ST_W_R;
      end
      ST_W_R: begin
        if (!ground) next_state = ST_F_R;
        else if (dig) next_state = ST_D_R;
        else if (bump_right) next_state = ST_W_L;
      end
      ST_F_L: begin
        if (ground) begin
          if (f_cnt >= 5'd20) next_state = ST_SPLAT;
          else next_state = ST_W_L;
        end else begin
          next_f_cnt = (f_cnt < 5'd20) ? f_cnt + 5'd1 : f_cnt;
        end
      end
      ST_F_R: begin
        if (ground) begin
          if (f_cnt >= 5'd20) next_state = ST_SPLAT;
          else next_state = ST_W_R;
        end else begin
          next_f_cnt = (f_cnt < 5'd20) ? f_cnt + 5'd1 : f_cnt;
        end
      end
      ST_D_L: begin
        if (!ground) next_state = ST_F_L;
      end
      ST_D_R: begin
        if (!ground) next_state = ST_F_R;
      end
      ST_SPLAT: begin
        next_state = ST_SPLAT;
      end
      default: next_state = ST_W_L;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      current_state <= ST_W_L;
      f_cnt <= 5'd0;
    end else begin
      current_state <= next_state;
      f_cnt <= next_f_cnt;
    end
  end

  assign walk_left = (current_state == ST_W_L);
  assign walk_right = (current_state == ST_W_R);
  assign aaah = (current_state == ST_F_L) || (current_state == ST_F_R);
  assign digging = (current_state == ST_D_L) || (current_state == ST_D_R);

endmodule
