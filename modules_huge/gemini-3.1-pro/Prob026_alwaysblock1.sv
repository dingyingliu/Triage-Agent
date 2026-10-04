module RefModule (
  input a,
  input b,
  output out_assign,
  output logic out_alwaysblock
);

  assign out_assign = a && b;

  always_comb begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule
