module RefModule (
  input in,
  input [1:0] state,
  output [1:0] next_state,
  output out
);

  logic [1:0] nxt;

  always_comb begin
    unique case (state)
      2'b00: nxt = in ? 2'b01 : 2'b00;
      2'b01: nxt = in ? 2'b01 : 2'b10;
      2'b10: nxt = in ? 2'b11 : 2'b00;
      2'b11: nxt = in ? 2'b01 : 2'b10;
    endcase
  end

  assign next_state = nxt;
  assign out = (state == 2'b11);

endmodule
