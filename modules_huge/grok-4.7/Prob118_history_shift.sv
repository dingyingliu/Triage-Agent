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

  logic [31:0] hist_next;

  always_comb begin
    case ({train_mispredicted, predict_valid})
      2'b10, 2'b11: hist_next = {train_history[30:0], train_taken};
      2'b01: hist_next = {predict_history[30:0], predict_taken};
      default: hist_next = predict_history;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      predict_history <= 32'b0;
    else
      predict_history <= hist_next;
  end

endmodule
