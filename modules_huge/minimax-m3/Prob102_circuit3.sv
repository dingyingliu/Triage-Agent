module RefModule (
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  output logic q
);

  logic ab_or;
  logic cd_or;
  logic combined;

  always_comb begin
    case ({a, b, c, d})
      4'b0000: combined = 1'b0;
      4'b0001: combined = 1'b0;
      4'b0010: combined = 1'b0;
      4'b0011: combined = 1'b0;
      4'b0100: combined = 1'b0;
      4'b0101: combined = 1'b1;
      4'b0110: combined = 1'b1;
      4'b0111: combined = 1'b1;
      4'b1000: combined = 1'b0;
      4'b1001: combined = 1'b1;
      4'b1010: combined = 1'b1;
      4'b1011: combined = 1'b1;
      4'b1100: combined = 1'b0;
      4'b1101: combined = 1'b1;
      4'b1110: combined = 1'b1;
      4'b1111: combined = 1'b1;
      default: combined = 1'b0;
    endcase
  end

  assign ab_or = a | b;
  assign cd_or = c | d;
  assign q = combined;

endmodule
