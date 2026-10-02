module RefModule (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  logic [3:0] q;

  always_ff @(posedge clk) begin
    if (reset) begin
      q <= 4'b0001;
    end else begin
      q[0] <= (~in[3] & (q[0] | q[3]));
      q[1] <= (in[3]  & (q[0] | q[3]));
      q[2] <= q[1];
      q[3] <= q[2];
    end
  end

  assign done = q[3];

endmodule
