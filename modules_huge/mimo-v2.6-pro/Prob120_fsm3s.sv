module RefModule (
  input clk,
  input in,
  input reset,
  output out
);

  logic [1:0] cur, nxt;

  always_comb begin
    case (cur)
      2'b00: nxt = in ? 2'b01 : 2'b00;
      2'b01: nxt = in ? 2'b01 : 2'b10;
      2'b10: nxt = in ? 2'b11 : 2'b00;
      2'b11: nxt = in ? 2'b01 : 2'b10;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      cur <= 2'b00;
    else
      cur <= nxt;
  end

  assign out = (cur == 2'b11);

endmodule
