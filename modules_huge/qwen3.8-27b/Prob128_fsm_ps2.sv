module RefModule (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  localparam [1:0] S_IDLE = 2'd0;
  localparam [1:0] S_SEC  = 2'd1;
  localparam [1:0] S_THR  = 2'd2;
  localparam [1:0] S_ACK  = 2'd3;

  reg [1:0] cur;
  reg [1:0] nxt;

  always_comb begin
    case (cur)
      S_IDLE: nxt = in[3] ? S_SEC : S_IDLE;
      S_SEC:  nxt = S_THR;
      S_THR:  nxt = S_ACK;
      S_ACK:  nxt = in[3] ? S_SEC : S_IDLE;
      default: nxt = S_IDLE;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      cur <= S_IDLE;
    else
      cur <= nxt;
  end

  assign done = (cur == S_ACK);

endmodule
