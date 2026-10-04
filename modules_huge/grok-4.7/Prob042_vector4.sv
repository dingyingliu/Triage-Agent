module RefModule (
  input [7:0] in,
  output [31:0] out
);
  logic [31:0] widened;
  always_comb begin
    widened[7:0] = in;
    widened[31:8] = {24{in[7]}};
  end
  assign out = widened;
endmodule
