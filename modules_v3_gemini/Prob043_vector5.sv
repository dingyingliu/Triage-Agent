module RefModule (
  input a,
  input b,
  input c,
  input d,
  input e,
  output logic [24:0] out
);

  wire [4:0] in_vec = {a, b, c, d, e};

  always_comb begin
    for (int i = 0; i < 5; i++) begin
      for (int j = 0; j < 5; j++) begin
        out[(4 - i) * 5 + (4 - j)] = ~(in_vec[4 - i] ^ in_vec[4 - j]);
      end
    end
  end

endmodule
