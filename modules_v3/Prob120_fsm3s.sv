module RefModule (
  input clk,
  input in,
  input reset,
  output out
);

  reg [1:0] cur = 2'd0;
  reg [1:0] nxt;

  always @* begin
    case ({cur, in})
      3'b000: nxt = 2'd0;
      3'b001: nxt = 2'd1;
      3'b010: nxt = 2'd2;
      3'b011: nxt = 2'd1;
      3'b100: nxt = 2'd0;
      3'b101: nxt = 2'd3;
      3'b110: nxt = 2'd2;
      3'b111: nxt = 2'd1;
    endcase
  end

  always @(posedge clk) begin
    cur <= reset ? 2'd0 : nxt;
  end

  assign out = &cur;

endmodule
