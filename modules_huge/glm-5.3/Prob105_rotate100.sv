module RefModule (
  input clk,
  input load,
  input [1:0] ena,
  input [99:0] data,
  output reg [99:0] q
);

  reg [99:0] nxt;

  always @* begin
    case (ena)
      2'b01: nxt = {q[0], q[99:1]};
      2'b10: nxt = {q[98:0], q[99]};
      default: nxt = q;
    endcase
    if (load)
      nxt = data;
  end

  always @(posedge clk)
    q <= nxt;

endmodule
