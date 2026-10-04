module RefModule (
  input clk,
  input x,
  output z
);

  reg qa = 1'b0;
  reg qb = 1'b0;
  reg qc = 1'b0;

  wire na = qa ^ x;
  wire nb = (~qb) & x;
  wire nc = (~qc) | x;

  always @(posedge clk) begin
    qa <= na;
    qb <= nb;
    qc <= nc;
  end

  assign z = ~(qa | qb | qc);

endmodule
