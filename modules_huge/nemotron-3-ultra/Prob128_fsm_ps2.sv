module RefModule (
  input  logic        clk,
  input  logic        reset,
  input  logic [7:0]  in,
  output logic        done
);

  typedef enum logic [1:0] {
    S_BYTE1 = 2'd0,
    S_BYTE2 = 2'd1,
    S_BYTE3 = 2'd2,
    S_DONE  = 2'd3
  } state_t;

  state_t current_state, next_state;

  always_comb begin
    next_state = current_state;
    unique case (current_state)
      S_BYTE1: if (in[3]) next_state = S_BYTE2;
      S_BYTE2:            next_state = S_BYTE3;
      S_BYTE3:            next_state = S_DONE;
      S_DONE:  if (in[3]) next_state = S_BYTE2;
               else       next_state = S_BYTE1;
    endcase
  end

  always_ff @(posedge clk) begin
    if (reset)
      current_state <= S_BYTE1;
    else
      current_state <= next_state;
  end

  assign done = (current_state == S_DONE);

endmodule
