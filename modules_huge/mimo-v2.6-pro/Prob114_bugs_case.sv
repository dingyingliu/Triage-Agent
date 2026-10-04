module RefModule (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [3:0] digit;
  reg hit;

  always @(*) begin
    digit = 4'd0;
    hit = 1'b1;
    case (code)
      8'h45: digit = 4'd0;
      8'h16: digit = 4'd1;
      8'h1e: digit = 4'd2;
      8'h26: digit = 4'd3;
      8'h25: digit = 4'd4;
      8'h2e: digit = 4'd5;
      8'h36: digit = 4'd6;
      8'h3d: digit = 4'd7;
      8'h3e: digit = 4'd8;
      8'h46: digit = 4'd9;
      default: hit = 1'b0;
    endcase
  end

  assign out = digit;
  assign valid = hit;

endmodule
