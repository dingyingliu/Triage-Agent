module RefModule (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] nxt_rule90 = {1'b0, q[511:1]} ^ {q[510:0], 1'b0};
  wire [511:0] d_in = load ? data : nxt_rule90;

  always @(posedge clk) begin
    q <= d_in;
  end

endmodule
