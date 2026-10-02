module RefModule (
  input [7:0] code,
  output reg [3:0] out,
  output reg valid
);

  function automatic [4:0] decode_scancode(input [7:0] sc);
    case (sc)
      8'h45: decode_scancode = {1'b1, 4'd0};
      8'h16: decode_scancode = {1'b1, 4'd1};
      8'h1e: decode_scancode = {1'b1, 4'd2};
      8'h26: decode_scancode = {1'b1, 4'd3};
      8'h25: decode_scancode = {1'b1, 4'd4};
      8'h2e: decode_scancode = {1'b1, 4'd5};
      8'h36: decode_scancode = {1'b1, 4'd6};
      8'h3d: decode_scancode = {1'b1, 4'd7};
      8'h3e: decode_scancode = {1'b1, 4'd8};
      8'h46: decode_scancode = {1'b1, 4'd9};
      default: decode_scancode = 5'b00000;
    endcase
  endfunction

  wire [4:0] decoded = decode_scancode(code);

  always_comb begin
    valid = decoded[4];
    out   = decoded[3:0];
  end

endmodule
