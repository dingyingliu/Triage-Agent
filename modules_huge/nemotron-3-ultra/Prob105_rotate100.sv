module RefModule (
  input  logic        clk,
  input  logic        load,
  input  logic [1:0]  ena,
  input  logic [99:0] data,
  output logic [99:0] q
);

  logic [99:0] nxt;

  always_comb begin
    unique case (ena)
      2'b01: nxt = {q[0], q[99:1]};
      2'b10: nxt = {q[98:0], q[99]};
      default: nxt = q;
    endcase
  end

  always_ff @(posedge clk) begin
    if (load)
      q <= data;
    else
      q <= nxt;
  end

endmodule
