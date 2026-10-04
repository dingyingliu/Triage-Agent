module RefModule (
  input clk,
  input [7:0] d,
  input reset,
  output logic [7:0] q
);

  wire [7:0] next_state;

  assign next_state = reset ? 8'b00110100 : d;

  always_ff @(negedge clk) begin
    q <= next_state;
  end

endmodule
