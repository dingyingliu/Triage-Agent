module RefModule (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] nxt_cnt = reset ? 4'b0000 : (q + 4'd1);

  always_ff @(posedge clk) begin
    q <= nxt_cnt;
  end

endmodule
