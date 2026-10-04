module RefModule (
  input clk,
  input x,
  output z
);

  reg ff_xor = 1'b0;
  reg ff_and = 1'b0;
  reg ff_or  = 1'b0;

  wire next_xor = ff_xor ^ x;
  wire next_and = (~ff_and) & x;
  wire next_or  = (~ff_or) | x;

  always @(posedge clk) begin
    ff_xor <= next_xor;
    ff_and <= next_and;
    ff_or  <= next_or;
  end

  assign z = ~(ff_xor | ff_and | ff_or);

endmodule
