module RefModule (
  input  logic        clk,
  input  logic        load,
  input  logic [511:0] data,
  output logic [511:0] q
);

  logic [511:0] next_state;

  assign next_state = {q[510:0], 1'b0} ^ {1'b0, q[511:1]};

  always_ff @(posedge clk) begin
    if (load)
      q <= data;
    else
      q <= next_state;
  end

endmodule
