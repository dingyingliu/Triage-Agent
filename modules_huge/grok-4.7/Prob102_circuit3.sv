module RefModule (
  input a,
  input b,
  input c,
  input d,
  output q
);

  logic ab_or, cd_or, q_int;

  always_comb begin
    ab_or = a | b;
    cd_or = c | d;
    case ({ab_or, cd_or})
      2'b11: q_int = 1'b1;
      default: q_int = 1'b0;
    endcase
  end

  assign q = q_int;

endmodule
