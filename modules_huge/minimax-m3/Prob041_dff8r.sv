module RefModule (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(posedge clk) begin
    case (1'b1)
      reset: q <= 8'b0;
      default: q <= d;
    endcase
  end

endmodule
