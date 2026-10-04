module RefModule (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  reg [7:0] state;

  always @(negedge clk) begin
    case (reset)
      1'b1: state <= 8'h34;
      1'b0: state <= d;
    endcase
  end

  always @* begin
    q = state;
  end

endmodule
