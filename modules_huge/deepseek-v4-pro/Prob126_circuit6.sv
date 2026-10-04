module RefModule (
  input [2:0] a,
  output reg [15:0] q
);

  always @(*) begin
    if (a == 3'd0)
      q = 16'h1232;
    else if (a == 3'd1)
      q = 16'haee0;
    else if (a == 3'd2)
      q = 16'h27d4;
    else if (a == 3'd3)
      q = 16'h5a0e;
    else if (a == 3'd4)
      q = 16'h2066;
    else if (a == 3'd5)
      q = 16'h64ce;
    else if (a == 3'd6)
      q = 16'hc526;
    else
      q = 16'h2f19;
  end

endmodule
