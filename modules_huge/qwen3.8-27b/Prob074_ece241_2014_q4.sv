module RefModule (
  input clk,
  input x,
  output z
);

  reg [2:0] state;

  initial state = 3'b000;

  always @(posedge clk) begin
    case (1'b1)
      1'b1: begin
        state[2] <= state[2] ^ x;
        state[1] <= (~state[1]) & x;
        state[0] <= (~state[0]) | x;
      end
    endcase
  end

  assign z = ~(state[2] | state[1] | state[0]);

endmodule
