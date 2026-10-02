module RefModule (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg r;

  always_ff @(posedge clk) begin
    r <= (a && b) || (a && r) || (b && r);
  end

  assign state = r;
  assign q = a ^ b ^ r;

endmodule
