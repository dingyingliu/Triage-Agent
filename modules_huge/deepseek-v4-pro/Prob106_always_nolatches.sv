module RefModule (
  input  [15:0] scancode,
  output logic  left,
  output logic  down,
  output logic  right,
  output logic  up
);

  logic [3:0] arrow_code;

  always_comb begin
    unique case (scancode)
      16'he06b: arrow_code = 4'b1000;
      16'he072: arrow_code = 4'b0100;
      16'he074: arrow_code = 4'b0010;
      16'he075: arrow_code = 4'b0001;
      default:  arrow_code = 4'b0000;
    endcase
  end

  assign {left, down, right, up} = arrow_code;

endmodule
