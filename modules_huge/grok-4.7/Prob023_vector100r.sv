module RefModule (
  input [99:0] in,
  output reg [99:0] out
);
  integer k;
  always @* begin
    for (k = 99; k >= 0; k = k - 1)
      out[99 - k] = in[k];
  end
endmodule
