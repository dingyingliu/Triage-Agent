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

  always @(posedge clk or posedge areset)
    if (areset)
      hist_reg = 32'b0;
    else
      case (1'b1)
        train_mispredicted: hist_reg <= {train_history, train_taken};
        predict_valid:      hist_reg <= {hist_reg, predict_taken};
        default:            hist_reg <= hist_reg;
      endcase

  assign predict_history = hist_reg;

endmodule
