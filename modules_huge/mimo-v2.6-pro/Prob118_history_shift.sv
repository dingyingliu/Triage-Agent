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

  logic [31:0] ghr;

  always @(posedge clk or posedge areset) begin
    if (areset) begin
      ghr <= 32'b0;
    end else begin
      case ({train_mispredicted, predict_valid})
        2'b10, 2'b11: ghr <= {train_history[30:0], train_taken};
        2'b01:        ghr <= {ghr[30:0], predict_taken};
        default:      ghr <= ghr;
      endcase
    end
  end

  assign predict_history = ghr;

endmodule
