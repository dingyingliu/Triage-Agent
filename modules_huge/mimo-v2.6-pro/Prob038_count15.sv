module RefModule (
  input clk,
  input reset,
  output reg [3:0] q
);

  wire [3:0] next_val;

  assign next_val = q + 4'd1;

  always @(posedge clk) begin
    case (reset)
      1'b1: q <= 4'd0;
      1'b0: q <= next_val;
    endcase
  end

endmodule
