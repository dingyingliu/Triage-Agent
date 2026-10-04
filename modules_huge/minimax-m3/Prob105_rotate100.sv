module RefModule (
  input clk,
  input load,
  input [1:0] ena,
  input [99:0] data,
  output [99:0] q
);

  reg [99:0] state;
  reg [99:0] next_state;

  always @(posedge clk)
    state <= next_state;

  always @* begin
    case (1'b1)
      load:
        next_state = data;
      (ena == 2'b01):
        next_state = {state[0], state[99:1]};
      (ena == 2'b10):
        next_state = {state[98:0], state[99]};
      default:
        next_state = state;
    endcase
  end

  assign q = state;

endmodule
