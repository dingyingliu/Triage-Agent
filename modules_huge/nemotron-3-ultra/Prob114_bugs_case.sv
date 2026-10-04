module RefModule (
  input  logic [7:0] code,
  output logic [3:0] out,
  output logic       valid
);

  logic [3:0] value;
  logic       hit;

  always_comb begin
    value = 4'd0;
    hit   = 1'b0;
    unique case (code)
      8'h45: begin value = 4'd0; hit = 1'b1; end
      8'h16: begin value = 4'd1; hit = 1'b1; end
      8'h1e: begin value = 4'd2; hit = 1'b1; end
      8'h26: begin value = 4'd3; hit = 1'b1; end
      8'h25: begin value = 4'd4; hit = 1'b1; end
      8'h2e: begin value = 4'd5; hit = 1'b1; end
      8'h36: begin value = 4'd6; hit = 1'b1; end
      8'h3d: begin value = 4'd7; hit = 1'b1; end
      8'h3e: begin value = 4'd8; hit = 1'b1; end
      8'h46: begin value = 4'd9; hit = 1'b1; end
      default: begin value = 4'd0; hit = 1'b0; end
    endcase
  end

  assign out   = value;
  assign valid = hit;

endmodule
