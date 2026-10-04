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
  logic [31:0] hist_next;

  always_comb begin
    case (1'b1)
      train_mispredicted: hist_next = {train_history, train_taken};
      predict_valid:      hist_next = {hist_reg, predict_taken};
      default:            hist_next = hist_reg;
    endcase
  end

  always_ff @(posedge clk or posedge areset) begin
    if (areset)
      hist_reg <= 32'h0;
    else
      hist_reg <= hist_next;
  end

  assign predict_history = hist_reg;

endmodule
