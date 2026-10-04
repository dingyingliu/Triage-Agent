module RefModule (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] left = {1'b0, q[511:1]};
  wire [511:0] right = {q[510:0], 1'b0};
  wire [511:0] center = q;

  wire [511:0] next_q = (center ^ right) | (~left & center);

  always @(posedge clk) begin
    if (load) begin
      q <= data;
    end else begin
      q <= next_q;
    end
  end

endmodule
