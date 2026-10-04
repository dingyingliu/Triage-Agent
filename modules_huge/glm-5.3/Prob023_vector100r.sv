module RefModule (
  input  [99:0] in,
  output [99:0]  out
);

  genvar k;
  generate
    for (k = 0; k < 100; k = k + 1) begin : rev
      assign out[k] = in[99 - k];
    end
  endgenerate

endmodule
