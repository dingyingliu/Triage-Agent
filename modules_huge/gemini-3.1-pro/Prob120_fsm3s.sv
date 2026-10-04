module RefModule (
  input clk,
  input in,
  input reset,
  output out
);

  typedef enum logic [1:0] {
    ST_0, ST_1, ST_2, ST_3
  } state_t;

  state_t curr_st;

  always_ff @(posedge clk) begin
    if (reset) begin
      curr_st <= ST_0;
    end else begin
      if (in) begin
        if (curr_st == ST_0) curr_st <= ST_1;
        else if (curr_st == ST_1) curr_st <= ST_1;
        else if (curr_st == ST_2) curr_st <= ST_3;
        else if (curr_st == ST_3) curr_st <= ST_1;
      end else begin
        if (curr_st == ST_0) curr_st <= ST_0;
        else if (curr_st == ST_1) curr_st <= ST_2;
        else if (curr_st == ST_2) curr_st <= ST_0;
        else if (curr_st == ST_3) curr_st <= ST_2;
      end
    end
  end

  assign out = (curr_st == ST_3);

endmodule
