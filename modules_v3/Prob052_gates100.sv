module RefModule (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [6:0] ones_count;
  integer idx;
  reg [6:0] acc;

  always @* begin
    acc = 7'd0;
    for (idx = 0; idx < 100; idx = idx + 1)
      acc = acc + {6'd0, in[idx]};
  end

  assign ones_count = acc;

  assign out_and = (ones_count == 7'd100);
  assign out_or  = (ones_count != 7'd0);
  assign out_xor = ones_count[0];

endmodule
