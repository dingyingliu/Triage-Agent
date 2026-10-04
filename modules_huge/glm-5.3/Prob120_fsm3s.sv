module RefModule (
  input clk,
  input in,
  input reset,
  output out
);

  localparam [1:0] S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;

  logic [1:0] cur, nxt;

  always_ff @(posedge clk) begin
    if (reset)
      cur <= S0;
    else
      cur <= nxt;
  end

  always_comb begin
    case (cur)
      S0: nxt = in ? S1 : S0;
      S1: nxt = in ? S1 : S2;
      S2: nxt = in ? S3 : S0;
      default: nxt = in ? S1 : S2;
    endcase
  end

  assign out = (cur == S3);

endmodule
