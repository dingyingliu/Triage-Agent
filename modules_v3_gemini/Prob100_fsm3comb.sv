module RefModule (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  assign out = &state;

  always_comb begin
    unique case ({state, in})
      3'b00_0: next_state = 2'b00;
      3'b00_1: next_state = 2'b01;
      3'b01_0: next_state = 2'b10;
      3'b01_1: next_state = 2'b01;
      3'b10_0: next_state = 2'b00;
      3'b10_1: next_state = 2'b11;
      3'b11_0: next_state = 2'b10;
      3'b11_1: next_state = 2'b01;
    endcase
  end

endmodule
