module RefModule (
  input clk,
  input [7:0] d,
  input areset,
  output reg [7:0] q
);

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: q <= 8'd0;
      1'b0: q <= d;
    endcase
  end

endmodule
