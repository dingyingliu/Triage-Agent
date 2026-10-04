module RefModule (
  input clk,
  input reset,
  output [3:0] q
);

  reg [3:0] count_val;

  always_ff @(posedge clk) begin
    count_val <= reset ? 4'b0000 : (count_val + 4'b0001);
  end

  assign q = count_val;

endmodule
