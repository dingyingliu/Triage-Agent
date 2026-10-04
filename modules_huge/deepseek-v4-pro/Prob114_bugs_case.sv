module RefModule (
  input  logic [7:0] code,
  output logic [3:0] out,
  output logic        valid
);

  logic [3:0] decoded;
  logic       matched;

  always_comb begin
    matched = 1'b1;
    decoded = 4'd0;

    case (code)
      8'h45: decoded = 4'd0;
      8'h16: decoded = 4'd1;
      8'h1e: decoded = 4'd2;
      8'h26: decoded = 4'd3;
      8'h25: decoded = 4'd4;
      8'h2e: decoded = 4'd5;
      8'h36: decoded = 4'd6;
      8'h3d: decoded = 4'd7;
      8'h3e: decoded = 4'd8;
      8'h46: decoded = 4'd9;
      default: matched = 1'b0;
    endcase
  end

  assign out   = matched ? decoded : 4'd0;
  assign valid = matched;

endmodule
