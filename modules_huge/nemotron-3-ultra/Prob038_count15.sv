module RefModule (
  input  logic        clk,
  input  logic        reset,
  output logic [3:0]  q
);

  logic [3:0] count;

  always_ff @(posedge clk) begin
    if (reset)
      count <= 4'd0;
    else
      count <= count + 4'd1;
  end

  assign q = count;

endmodule
