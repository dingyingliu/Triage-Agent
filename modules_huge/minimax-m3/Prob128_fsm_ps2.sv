module RefModule (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  parameter [1:0] IDLE = 2'd0,
                 RX1  = 2'd1,
                 RX2  = 2'd2,
                 FLAG = 2'd3;

  reg [1:0] stat;
  reg [1:0] nxt;

  wire high = in[3];

  always @* begin
    case (stat)
      IDLE: nxt = high ? RX1  : IDLE;
      RX1:  nxt = RX2;
      RX2:  nxt = FLAG;
      FLAG: nxt = high ? RX1  : IDLE;
      default: nxt = IDLE;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      stat <= IDLE;
    else
      stat <= nxt;
  end

  assign done = (stat == FLAG);

endmodule
