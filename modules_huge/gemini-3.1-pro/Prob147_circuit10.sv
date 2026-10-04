module RefModule (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg ff_val;
  wire next_ff_val;
  wire out_q;

  assign next_ff_val = (a & b) | (a & ff_val) | (b & ff_val);
  assign out_q = a ^ b ^ ff_val;

  always_ff @(posedge clk) begin
    ff_val <= next_ff_val;
  end

  assign q = out_q;
  assign state = ff_val;

endmodule
