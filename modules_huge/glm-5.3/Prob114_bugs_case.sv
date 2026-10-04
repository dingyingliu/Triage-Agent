module RefModule (
  input [7:0] code,
  output reg [3:0] out,
  output reg valid
);

  logic [3:0] key;
  logic hit;

  always_comb begin
    hit = 1'b0;
    key = 4'd0;
    case (code)
      8'h45: begin key = 4'd0; hit = 1'b1; end
      8'h16: begin key = 4'd1; hit = 1'b1; end
      8'h1e: begin key = 4'd2; hit = 1'b1; end
      8'h26: begin key = 4'd3; hit = 1'b1; end
      8'h25: begin key = 4'd4; hit = 1'b1; end
      8'h2e: begin key = 4'd5; hit = 1'b1; end
      8'h36: begin key = 4'd6; hit = 1'b1; end
      8'h3d: begin key = 4'd7; hit = 1'b1; end
      8'h3e: begin key = 4'd8; hit = 1'b1; end
      8'h46: begin key = 4'd9; hit = 1'b1; end
      default: hit = 1'b0;
    endcase
  end

  always_comb begin
    out = key;
    valid = hit;
  end

endmodule
