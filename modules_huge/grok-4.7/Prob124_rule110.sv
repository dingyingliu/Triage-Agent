module RefModule (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);
  wire [511:0] hi_side = {1'b0, q[511:1]};
  wire [511:0] lo_side = {q[510:0], 1'b0};
  wire [511:0] evolved = ~(
    (hi_side & q & lo_side) |
    (~hi_side & ~q & ~lo_side) |
    (hi_side & ~q & ~lo_side)
  );
  always @(posedge clk) begin
    if (load)
      q <= data;
    else
      q <= evolved;
  end
endmodule
