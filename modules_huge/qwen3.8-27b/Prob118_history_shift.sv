module RefModule (
  input clk,
  input areset,
  input predict_valid,
  input predict_taken,
  output logic [31:0] predict_history,

  input train_mispredicted,
  input train_taken,
  input [31:0] train_history
);

  logic [31:0] hist_reg;
  logic [31:0] next_hist;

  assign predict_history = hist_reg;

  always_comb begin
    if (train_mispredicted)
      next_hist = {train_history, train_taken};
    else if (predict_valid)
      next_hist = {hist_reg, predict_taken};
    else
      next_hist = hist_reg;
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      hist_reg <= 32'd0;
    else
      hist_reg <= next_hist;
  end

endmodule
