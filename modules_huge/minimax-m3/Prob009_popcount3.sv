module RefModule (
  input  [2:0] in,
  output reg [1:0] out
);

  reg [1:0] count;

  always @(*) begin
    case (in)
      3'b000: count = 2'd0;
      3'b001: count = 2'd1;
      3'b010: count = 2'd1;
      3'b011: count = 2'd2;
      3'b100: count = 2'd1;
      3'b101: count = 2'd2;
      3'b110: count = 2'd2;
      3'b111: count = 2'd3;
    endcase
    out = count;
  end

endmodule
