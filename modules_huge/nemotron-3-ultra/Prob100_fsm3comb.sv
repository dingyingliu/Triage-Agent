module RefModule (
  input  logic        in,
  input  logic [1:0]  state,
  output logic [1:0]  next_state,
  output logic        out
);

  typedef enum logic [1:0] { S_A = 2'b00, S_B = 2'b01, S_C = 2'b10, S_D = 2'b11 } state_t;

  always_comb begin
    unique case (state_t'(state))
      S_A: next_state = in ? S_B : S_A;
      S_B: next_state = in ? S_B : S_C;
      S_C: next_state = in ? S_D : S_A;
      S_D: next_state = in ? S_B : S_C;
    endcase
  end

  assign out = (state == S_D);

endmodule
