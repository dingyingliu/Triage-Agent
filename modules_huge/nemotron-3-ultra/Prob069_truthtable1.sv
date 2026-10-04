module RefModule (
  input  logic x3,
  input  logic x2,
  input  logic x1,
  output logic f
);

  logic [2:0] in_vec;
  assign in_vec = {x3, x2, x1};

  always_comb begin
    unique case (in_vec)
      3'b010, 3'b011, 3'b101, 3'b111: f = 1'b1;
      default:                         f = 1'b0;
    endcase
  end

endmodule
