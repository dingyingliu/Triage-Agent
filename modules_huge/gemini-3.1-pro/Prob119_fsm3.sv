module RefModule (
  input clk,
  input in,
  input areset,
  output out
);

  typedef enum logic [1:0] {
    S_0 = 2'b00,
    S_1 = 2'b01,
    S_2 = 2'b10,
    S_3 = 2'b11
  } state_t;

  state_t curr_st, next_st;

  always_comb begin
    if (in) begin
      if (curr_st == S_0) next_st = S_1;
      else if (curr_st == S_1) next_st = S_1;
      else if (curr_st == S_2) next_st = S_3;
      else next_st = S_1;
    end else begin
      if (curr_st == S_0) next_st = S_0;
      else if (curr_st == S_1) next_st = S_2;
      else if (curr_st == S_2) next_st = S_0;
      else next_st = S_2;
    end
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      curr_st <= S_0;
    else
      curr_st <= next_st;
  end

  assign out = (curr_st == S_3);

endmodule
