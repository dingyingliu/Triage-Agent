module RefModule (
  input clk,
  input j,
  input k,
  output reg Q
);

  wire nq;
  wire set_n;
  wire clr_n;
  wire toggle;

  assign nq    = ~Q;
  assign set_n = ~(j & nq);
  assign clr_n = ~(k & Q);
  assign toggle = j & k;

  always @(posedge clk) begin
    case ({j, k})
      2'b00: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule
