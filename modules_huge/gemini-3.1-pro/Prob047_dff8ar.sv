module RefModule (
  input clk,
  input [7:0] d,
  input areset,
  output logic [7:0] q
);

  always_ff @(posedge clk or posedge areset) begin
    q <= areset ? 8'h00 : d;
  end

endmodule
