module RefModule (
  input  logic clk,
  input  logic a,
  input  logic b,
  output logic q,
  output logic state
);

  logic mem;

  always_ff @(posedge clk) begin
    mem <= (a & b) | (a & mem) | (b & mem);
  end

  assign q     = a ^ b ^ mem;
  assign state = mem;

endmodule
