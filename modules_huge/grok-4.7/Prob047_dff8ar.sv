module RefModule (
  input clk,
  input [7:0] d,
  input areset,
  output reg [7:0] q
);

  genvar idx;
  generate
    for (idx = 0; idx < 8; idx = idx + 1) begin : dff_bank
      always @(posedge clk or posedge areset) begin
        case (areset)
          1'b1: q[idx] <= 1'b0;
          default: q[idx] <= d[idx];
        endcase
      end
    end
  endgenerate

endmodule
