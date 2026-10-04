module RefModule (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  reg [1:0] current_state, next_state;
  localparam IDLE = 2'd0, SECOND = 2'd1, THIRD = 2'd2, COMPLETE = 2'd3;

  always @(*) begin
    case (current_state)
      IDLE:     next_state = in[3] ? SECOND : IDLE;
      SECOND:   next_state = THIRD;
      THIRD:    next_state = COMPLETE;
      COMPLETE: next_state = in[3] ? SECOND : IDLE;
      default:  next_state = IDLE;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      current_state <= IDLE;
    else
      current_state <= next_state;
  end

  assign done = (current_state == COMPLETE);

endmodule
