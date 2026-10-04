module RefModule (
  input clk,
  input [7:0] d,
  input areset,
  output reg [7:0] q
);

  always @(posedge clk, posedge areset) begin
    case (areset)
      1'b1: q <= 8'b00000000;
      1'b0: q <= d;
    endcase
  end

endmodule
