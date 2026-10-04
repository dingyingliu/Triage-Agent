module RefModule (
  input [7:0] in,
  output [7:0] out
);

  genvar k;
  generate
    for (k = 0; k < 8; k = k + 1) begin : rev
      assign out[k] = in[7 - k];
    end
  endgenerate

endmodule
