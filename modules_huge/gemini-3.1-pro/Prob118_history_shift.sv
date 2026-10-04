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

  wire [31:0] nxt_hist;

  assign nxt_hist = train_mispredicted ? {train_history[30:0], train_taken} :
                    predict_valid      ? {predict_history[30:0], predict_taken} :
                                         predict_history;

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      predict_history <= 32'h00000000;
    end else begin
      predict_history <= nxt_hist;
    end
  end

endmodule
