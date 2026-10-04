module RefModule (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  wire [4:0] vec = {a, b, c, d, e};

  genvar i;
  genvar j;
  generate
    for (i = 0; i < 5; i = i + 1) begin : row
      for (j = 0; j < 5; j = j + 1) begin : col
        assign out[i*5 + j] = vec[i] ~^ vec[j];
      end
    end
  endgenerate

endmodule
