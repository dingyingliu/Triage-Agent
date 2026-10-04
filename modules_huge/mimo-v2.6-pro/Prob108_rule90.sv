module RefModule (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] nxt;
  assign nxt = {q[510:0], 1'b0} ^ {1'b0, q[511:1]};

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      1'b0: q <= nxt;
    endcase
  end

endmodule
