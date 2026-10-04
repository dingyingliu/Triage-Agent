module RefModule (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] left_shift  = {q[510:0], 1'b0};
  wire [511:0] right_shift = {1'b0, q[511:1]};
  wire [511:0] evolved     = left_shift ^ right_shift;

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      default: q <= evolved;
    endcase
  end

endmodule
