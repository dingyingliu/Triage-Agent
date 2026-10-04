module RefModule (
  input  logic [99:0] in,
  output logic [99:0] out
);

  logic [99:0] rev;

  always_comb begin
    for (int k = 0; k < 100; k++) begin
      rev[k] = in[99 - k];
    end
  end

  assign out = rev;

endmodule
