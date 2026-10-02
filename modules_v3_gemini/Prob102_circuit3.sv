module RefModule (
  input a,
  input b,
  input c,
  input d,
  output logic q
);

  always_comb begin
    case ({a | b, c | d})
      2'b11:   q = 1'b1;
      default: q = 1'b0;
    endcase
  end

endmodule
