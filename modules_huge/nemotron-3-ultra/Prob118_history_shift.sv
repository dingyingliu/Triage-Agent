module RefModule (
  input  logic        clk,
  input  logic        areset,
  input  logic        predict_valid,
  input  logic        predict_taken,
  output logic [31:0] predict_history,
  input  logic        train_mispredicted,
  input  logic        train_taken,
  input  logic [31:0] train_history
);

  logic [31:0] history_reg;

  always_ff @(posedge clk or posedge areset) begin
    if (areset) begin
      history_reg <= 32'd0;
    end else begin
      unique case (1'b1)
        train_mispredicted: history_reg <= {train_history, train_taken};
        predict_valid:      history_reg <= {history_reg, predict_taken};
        default:            history_reg <= history_reg;
      endcase
    end
  end

  assign predict_history = history_reg;

endmodule
