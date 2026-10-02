module RefModule (
  input clk,
  input in,
  input areset,
  output out
);

  localparam S_A = 2'b00;
  localparam S_B = 2'b01;
  localparam S_C = 2'b11;
  localparam S_D = 2'b10;

  reg [1:0] current_state;

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      current_state <= S_A;
    end else begin
      unique case (current_state)
        S_A: current_state <= in ? S_B : S_A;
        S_B: current_state <= in ? S_B : S_C;
        S_C: current_state <= in ? S_D : S_A;
        S_D: current_state <= in ? S_B : S_C;
        default: current_state <= S_A;
      endcase
    end
  end

  assign out = (current_state == S_D);

endmodule
