module RefModule (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] shifted_left;
  wire [511:0] shifted_right;
  wire [511:0] next_state;

  assign shifted_left  = {q[510:0], 1'b0};
  assign shifted_right = {1'b0, q[511:1]};
  assign next_state    = shifted_left ^ shifted_right;

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      1'b0: q <= next_state;
    endcase
  end

endmodule
