module RefModule (
  input clk,
  input x,
  output z
);

  logic [2:0] q = 3'b000;
  logic [2:0] nxt;

  always_comb begin
    unique case (1'b1)
      1'b1: nxt = { q[2] ^ x, x & ~q[1], x | ~q[0] };
    endcase
  end

  always_ff @(posedge clk) begin
    q <= nxt;
  end

  assign z = ~(q[0] | q[1] | q[2]);

endmodule
