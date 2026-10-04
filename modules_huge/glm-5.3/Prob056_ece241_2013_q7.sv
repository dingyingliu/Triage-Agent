module RefModule (
  input clk,
  input j,
  input k,
  output reg Q
);

  reg [1:0] jk_pair;

  always @(*) begin
    jk_pair = {j, k};
  end

  always @(posedge clk) begin
    case (jk_pair)
      2'b00: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule
