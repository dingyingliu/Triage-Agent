module RefModule
(
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  output logic out,
  output logic out_n
);

  logic and_left;
  logic and_right;

  always_comb begin
    case ({a, b})
      2'b11: and_left = 1'b1;
      default: and_left = 1'b0;
    endcase
  end

  always_comb begin
    case ({c, d})
      2'b11: and_right = 1'b1;
      default: and_right = 1'b0;
    endcase
  end

  always_comb begin
    case ({and_left, and_right})
      2'b00: out = 1'b0;
      default: out = 1'b1;
    endcase
  end

  always_comb out_n = ~out;

endmodule
