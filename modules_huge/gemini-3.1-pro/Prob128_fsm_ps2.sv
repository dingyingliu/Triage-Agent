module RefModule (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  reg [1:0] current_state;
  reg [1:0] next_state;

  wire bit3 = in[3];

  always @(*) begin
    if (current_state == 2'b00 || current_state == 2'b11) begin
      next_state = bit3 ? 2'b01 : 2'b00;
    end else if (current_state == 2'b01) begin
      next_state = 2'b10;
    end else begin
      next_state = 2'b11;
    end
  end

  always @(posedge clk) begin
    if (reset) begin
      current_state <= 2'b00;
    end else begin
      current_state <= next_state;
    end
  end

  assign done = (current_state == 2'b11);

endmodule
