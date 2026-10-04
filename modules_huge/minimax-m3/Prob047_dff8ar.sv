module TopModule (
  input clk,
  input areset,
  input [7:0] d,
  output reg [7:0] q
);

  reg [7:0] state;

  always @(posedge clk or posedge areset) begin
    case (areset)
      1'b1: state <= 8'd0;
      default: state <= d;
    endcase
  end

  assign q = state;

endmodule
