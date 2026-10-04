module RefModule (
  input  logic [7:0] in,
  output logic [7:0] out
);

  logic [7:0] rev;

  always_comb begin
    for (int i = 0; i < 8; i++) begin
      rev[i] = in[7 - i];
    end
  end

  assign out = rev;

endmodule
