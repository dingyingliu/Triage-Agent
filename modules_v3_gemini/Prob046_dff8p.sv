module RefModule (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] next_q = reset ? 8'b0011_0100 : d;

  always_ff @(negedge clk) begin
    q <= next_q;
  end

endmodule
