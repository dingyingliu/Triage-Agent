module RefModule (
  input [1:0] A,
  input [1:0] B,
  output logic z
);

  always_comb begin
    case (A ^ B)
      2'b00: z = 1'b1;
      default: z = 1'b0;
    endcase
  end

endmodule
