module RefModule (
  input x3,
  input x2,
  input x1,
  output f
);

  logic [2:0] sel;
  logic out_val;

  assign sel = {x3, x2, x1};

  always_comb begin
    case (sel)
      3'b010: out_val = 1'b1;
      3'b011: out_val = 1'b1;
      3'b101: out_val = 1'b1;
      3'b111: out_val = 1'b1;
      default: out_val = 1'b0;
    endcase
  end

  assign f = out_val;

endmodule
