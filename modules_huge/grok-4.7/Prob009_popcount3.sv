module RefModule (
  input [2:0] in,
  output [1:0] out
);
  reg [1:0] cnt;
  always @* begin
    case (in)
      3'b000: cnt = 2'd0;
      3'b001: cnt = 2'd1;
      3'b010: cnt = 2'd1;
      3'b011: cnt = 2'd2;
      3'b100: cnt = 2'd1;
      3'b101: cnt = 2'd2;
      3'b110: cnt = 2'd2;
      3'b111: cnt = 2'd3;
    endcase
  end
  assign out = cnt;
endmodule
