module RefModule (
  input  [7:0] in,
  output logic [31:0] out
);

  always_comb begin
    out[7:0] = in;
    out[31:8] = in[7] ? 24'hFFFFFF : 24'h000000;
  end

endmodule
