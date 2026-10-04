module RefModule (
  input [7:0] code,
  output reg [3:0] out,
  output reg valid
);

  wire hit0 = (code == 8'h45);
  wire hit1 = (code == 8'h16);
  wire hit2 = (code == 8'h1e);
  wire hit3 = (code == 8'h26);
  wire hit4 = (code == 8'h25);
  wire hit5 = (code == 8'h2e);
  wire hit6 = (code == 8'h36);
  wire hit7 = (code == 8'h3d);
  wire hit8 = (code == 8'h3e);
  wire hit9 = (code == 8'h46);

  always @(*) begin
    valid = hit0 | hit1 | hit2 | hit3 | hit4 | hit5 | hit6 | hit7 | hit8 | hit9;
    if (hit1)
      out = 4'd1;
    else if (hit2)
      out = 4'd2;
    else if (hit3)
      out = 4'd3;
    else if (hit4)
      out = 4'd4;
    else if (hit5)
      out = 4'd5;
    else if (hit6)
      out = 4'd6;
    else if (hit7)
      out = 4'd7;
    else if (hit8)
      out = 4'd8;
    else if (hit9)
      out = 4'd9;
    else
      out = 4'd0;
  end

endmodule
