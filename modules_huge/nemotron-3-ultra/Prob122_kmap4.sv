module RefModule (
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  output logic out
);

  logic [3:0] sel;

  assign sel = {a, b, c, d};

  always_comb begin
    unique case (sel)
      4'h0: out = 1'b0;
      4'h1: out = 1'b1;
      4'h2: out = 1'b1;
      4'h3: out = 1'b0;
      4'h4: out = 1'b1;
      4'h5: out = 1'b0;
      4'h6: out = 1'b0;
      4'h7: out = 1'b1;
      4'h8: out = 1'b1;
      4'h9: out = 1'b0;
      4'hA: out = 1'b0;
      4'hB: out = 1'b1;
      4'hC: out = 1'b0;
      4'hD: out = 1'b1;
      4'hE: out = 1'b1;
      4'hF: out = 1'b0;
    endcase
  end

endmodule
