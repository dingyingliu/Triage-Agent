module RefModule (
  input  [7:0] in,
  output [2:0] pos
);

  reg [2:0] result;

  always @(*) begin
    if (in[0])
      result = 3'd0;
    else if (in[1])
      result = 3'd1;
    else if (in[2])
      result = 3'd2;
    else if (in[3])
      result = 3'd3;
    else if (in[4])
      result = 3'd4;
    else if (in[5])
      result = 3'd5;
    else if (in[6])
      result = 3'd6;
    else if (in[7])
      result = 3'd7;
    else
      result = 3'd0;
  end

  assign pos = result;

endmodule
