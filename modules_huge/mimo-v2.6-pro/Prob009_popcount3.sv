module RefModule (
  input [2:0] in,
  output [1:0] out
);

  logic [1:0] tally;

  always_comb begin
    case (in)
      3'b000: tally = 2'd0;
      3'b001: tally = 2'd1;
      3'b010: tally = 2'd1;
      3'b011: tally = 2'd2;
      3'b100: tally = 2'd1;
      3'b101: tally = 2'd2;
      3'b110: tally = 2'd2;
      3'b111: tally = 2'd3;
    endcase
  end

  assign out = tally;

endmodule
