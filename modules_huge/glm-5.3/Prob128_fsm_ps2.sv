module RefModule (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  localparam S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;

  reg [1:0] ps;
  reg [1:0] ns;
  wire flag = in[3];

  always_comb begin
    case (ps)
      S0: ns = flag ? S1 : S0;
      S1: ns = S2;
      S2: ns = S3;
      default: ns = flag ? S1 : S0;
    endcase
  end

  always_ff @(posedge clk) begin
    if (reset)
      ps <= S0;
    else
      ps <= ns;
  end

  assign done = (ps == S3);

endmodule
