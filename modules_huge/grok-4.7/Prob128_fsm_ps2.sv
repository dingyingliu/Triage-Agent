module RefModule (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  reg hunt, mid, last, flag;

  always @(posedge clk) begin
    if (reset) begin
      hunt <= 1'b1;
      mid  <= 1'b0;
      last <= 1'b0;
      flag <= 1'b0;
    end else begin
      hunt <= (hunt & ~in[3]) | (flag & ~in[3]);
      mid  <= (hunt &  in[3]) | (flag &  in[3]);
      last <= mid;
      flag <= last;
    end
  end

  assign done = flag;

endmodule
