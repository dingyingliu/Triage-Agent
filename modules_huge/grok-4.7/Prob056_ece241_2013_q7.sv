module RefModule (
  input clk,
  input j,
  input k,
  output reg Q
);

  wire [1:0] jk_pair;
  reg q_next;

  assign jk_pair = {j, k};

  always @(*) begin
    case (jk_pair)
      2'b00: q_next = Q;
      2'b01: q_next = 1'b0;
      2'b10: q_next = 1'b1;
      default: q_next = ~Q;
    endcase
  end

  always @(posedge clk)
    Q <= q_next;

endmodule
