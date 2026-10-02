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

  logic [31:0] nxt;

  always_comb begin
    case ({train_mispredicted, predict_valid})
      2'b10, 2'b11: nxt = {train_history[30:0], train_taken};
      2'b01:        nxt = {predict_history[30:0], predict_taken};
      default:      nxt = predict_history;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset)
      predict_history = 32'd0;
    else
      predict_history <= nxt;
  end

endmodule
