module RefModule (
  input  logic        clk,
  input  logic        reset,
  input  logic [7:0]  d,
  output logic [7:0]  q
);

  logic [7:0] state;

  always_ff @(posedge clk) begin
    if (reset)
      state <= '0;
    else
      state <= d;
  end

  assign q = state;

endmodule
