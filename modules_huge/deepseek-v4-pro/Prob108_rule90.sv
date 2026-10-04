module RefModule (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] left_neighbors;
  wire [511:0] right_neighbors;
  wire [511:0] next_state;

  assign left_neighbors  = {1'b0, q[511:1]};
  assign right_neighbors = {q[510:0], 1'b0};
  assign next_state = left_neighbors ^ right_neighbors;

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      1'b0: q <= next_state;
    endcase
  end

endmodule
