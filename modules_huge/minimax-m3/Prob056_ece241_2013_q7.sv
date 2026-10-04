module RefModule (
  input clk,
  input j,
  input k,
  output reg Q
);

  reg mem;
  wire toggle;

  assign toggle = j & k;

  always @(posedge clk) begin
    if (toggle)
      mem <= ~mem;
    else if (j)
      mem <= 1'b1;
    else if (k)
      mem <= 1'b0;
  end

  always @(*) begin
    Q = mem;
  end

endmodule
