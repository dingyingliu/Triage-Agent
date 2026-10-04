module RefModule (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  logic mem;
  logic nxt;

  always_comb begin
    case ({a, b, mem})
      3'b000: nxt = 1'b0;
      3'b001: nxt = 1'b0;
      3'b010: nxt = 1'b0;
      3'b011: nxt = 1'b1;
      3'b100: nxt = 1'b0;
      3'b101: nxt = 1'b1;
      3'b110: nxt = 1'b1;
      3'b111: nxt = 1'b1;
      default: nxt = 1'b0;
    endcase
  end

  always_ff @(posedge clk) begin
    mem <= nxt;
  end

  assign state = mem;
  assign q = a ^ b ^ mem;

endmodule
