module RefModule (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  localparam S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;
  logic [1:0] cur, nxt;

  always_comb begin
    case (cur)
      S0: nxt = in[3] ? S1 : S0;
      S1: nxt = S2;
      S2: nxt = S3;
      default: nxt = in[3] ? S1 : S0;
    endcase
  end

  always_ff @(posedge clk) begin
    if (reset)
      cur <= S0;
    else
      cur <= nxt;
  end

  assign done = (cur == S3);

endmodule
