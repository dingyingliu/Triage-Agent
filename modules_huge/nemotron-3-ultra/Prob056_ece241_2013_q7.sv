module RefModule (
  input  logic clk,
  input  logic j,
  input  logic k,
  output logic Q
);

  logic next_Q;

  always_comb begin
    case ({j, k})
      2'b00: next_Q = Q;
      2'b01: next_Q = 1'b0;
      2'b10: next_Q = 1'b1;
      2'b11: next_Q = ~Q;
    endcase
  end

  always_ff @(posedge clk) begin
    Q <= next_Q;
  end

endmodule
