module RefModule (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] nxt_state;
  assign nxt_state = {1'b0, q[511:1]} ^ {q[510:0], 1'b0};

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      default: q <= nxt_state;
    endcase
  end

endmodule
