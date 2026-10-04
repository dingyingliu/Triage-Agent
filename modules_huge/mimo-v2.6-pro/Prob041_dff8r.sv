module RefModule (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(posedge clk) begin
    case (reset)
      1'b1: q <= 8'b00000000;
      1'b0: q <= d;
    endcase
  end

endmodule
