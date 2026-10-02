module RefModule (
  input clk,
  input [7:0] d,
  input areset,
  output reg [7:0] q
);

  always_ff @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: q <= 8'h00;
      default: q <= d;
    endcase
  end

endmodule
