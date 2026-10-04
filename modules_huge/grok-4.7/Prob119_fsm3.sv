module RefModule (
  input clk,
  input in,
  input areset,
  output out
);

  localparam [1:0] S_A = 2'b00, S_B = 2'b11, S_C = 2'b01, S_D = 2'b10;
  reg [1:0] cur, nxt;

  always @(*) begin
    case (cur)
      S_A: nxt = in ? S_B : S_A;
      S_B: nxt = in ? S_B : S_C;
      S_C: nxt = in ? S_D : S_A;
      S_D: nxt = in ? S_B : S_C;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S_A;
    else
      cur <= nxt;
  end

  assign out = (cur == S_D);

endmodule
