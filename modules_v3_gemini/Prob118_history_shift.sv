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

  logic [31:0] next_hist;

  always_comb begin
    casez ({train_mispredicted, predict_valid})
      2'b1?:   next_hist = {train_history[30:0], train_taken};
      2'b01:   next_hist = {predict_history[30:0], predict_taken};
      default: next_hist = predict_history;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      predict_history <= 32'd0;
    else
      predict_history <= next_hist;
  end

endmodule
