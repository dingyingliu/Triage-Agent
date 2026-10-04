module RefModule (
  input clk,
  input in,
  input areset,
  output out
);

  logic [1:0] cur_state;
  logic [1:0] nxt_state;

  localparam logic [1:0] S0 = 2'b00;
  localparam logic [1:0] S1 = 2'b01;
  localparam logic [1:0] S2 = 2'b10;
  localparam logic [1:0] S3 = 2'b11;

  always_comb begin
    case (cur_state)
      S0: nxt_state = in ? S1 : S0;
      S1: nxt_state = in ? S1 : S2;
      S2: nxt_state = in ? S3 : S0;
      S3: nxt_state = in ? S1 : S2;
      default: nxt_state = S0;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      cur_state <= S0;
    else
      cur_state <= nxt_state;
  end

  assign out = (cur_state == S3);

endmodule
