module RefModule (
  input clk,
  input load,
  input [1:0] ena,
  input [99:0] data,
  output reg [99:0] q
);

  wire [99:0] nxt_val;

  assign nxt_val = load ? data :
                   (ena == 2'b01) ? {q[0], q[99:1]} :
                   (ena == 2'b10) ? {q[98:0], q[99]} : q;

  always @(posedge clk) begin
    q <= nxt_val;
  end

endmodule
