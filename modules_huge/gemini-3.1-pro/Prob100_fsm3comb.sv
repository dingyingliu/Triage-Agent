module RefModule (
  input in,
  input [1:0] state,
  output [1:0] next_state,
  output out
);

  assign out = state[1] & state[0];

  assign next_state[0] = in;
  assign next_state[1] = in ? (state[1] & ~state[0]) : state[0];

endmodule
