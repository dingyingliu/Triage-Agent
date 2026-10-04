module RefModule (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  always @(*) begin
    if (state == 2'b00)
      next_state = in ? 2'b01 : 2'b00;
    else if (state == 2'b01)
      next_state = in ? 2'b01 : 2'b10;
    else if (state == 2'b10)
      next_state = in ? 2'b11 : 2'b00;
    else
      next_state = in ? 2'b01 : 2'b10;
  end

  assign out = state[1] & state[0];

endmodule
