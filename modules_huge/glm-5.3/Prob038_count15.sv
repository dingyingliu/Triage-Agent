module RefModule (
  input clk,
  input reset,
  output reg [3:0] q
);

  always @(posedge clk) begin
    case (reset)
      1'b1: q <= 4'd0;
      default: q <= q + 4'd1;
    endcase
  end

endmodule
