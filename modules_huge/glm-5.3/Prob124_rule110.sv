module RefModule (
  input  clk,
  input  load,
  input  [511:0] data,
  output reg [511:0] q
);

  wire [511:0] left  = {1'b0, q[511:1]};
  wire [511:0] right = {q[510:0], 1'b0};
  wire [511:0] step  = (left & (q ^ right)) | (~left & (q | right));

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      default: q <= step;
    endcase
  end

endmodule
