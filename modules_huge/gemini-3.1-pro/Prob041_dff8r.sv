module RefModule (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] next_state;
  assign next_state = reset ? 8'h00 : d;

  always @(posedge clk) begin
    q <= next_state;
  end

endmodule
