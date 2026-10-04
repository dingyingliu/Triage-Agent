module RefModule (
  input  logic        clk,
  input  logic [7:0]  d,
  input  logic        reset,
  output logic [7:0]  q
);

  always_ff @(negedge clk) begin
    unique case (reset)
      1'b1: q <= 8'h34;
      1'b0: q <= d;
    endcase
  end

endmodule
