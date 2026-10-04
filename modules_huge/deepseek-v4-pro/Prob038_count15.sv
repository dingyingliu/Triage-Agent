module RefModule (
  input clk,
  input reset,
  output reg [3:0] q
);

  reg [3:0] count_next;
  reg [3:0] count_reg;

  always @(posedge clk) begin
    if (reset)
      count_reg <= 4'd0;
    else
      count_reg <= count_next;
  end

  always @* begin
    count_next = count_reg + 4'd1;
  end

  always @* begin
    q = count_reg;
  end

endmodule
