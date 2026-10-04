module RefModule (
  input in,
  input [1:0] state,
  output [1:0] next_state,
  output out
);

  wire [1:0] trans [0:3];
  assign trans[0] = in ? 2'b01 : 2'b00;
  assign trans[1] = in ? 2'b01 : 2'b10;
  assign trans[2] = in ? 2'b11 : 2'b00;
  assign trans[3] = in ? 2'b01 : 2'b10;

  assign next_state = trans[state];
  assign out = state[1] & state[0];

endmodule
