module RefModule (
  input clk,
  input x,
  output z
);

  reg q2 = 1'b0;
  reg q1 = 1'b0;
  reg q0 = 1'b0;

  wire d2 = q2 ^ x;
  wire d1 = ~q1 & x;
  wire d0 = ~q0 | x;

  always @(posedge clk) begin
    q2 <= d2;
    q1 <= d1;
    q0 <= d0;
  end

  assign z = ~(q2 | q1 | q0);

endmodule
