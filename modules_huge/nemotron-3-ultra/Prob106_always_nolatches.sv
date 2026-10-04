module RefModule (
  input  logic [15:0] scancode,
  output logic        left,
  output logic        down,
  output logic        right,
  output logic        up
);

  logic [3:0] dir;

  always_comb begin
    dir = 4'b0;
    unique case (scancode)
      16'he06b: dir[2] = 1'b1;
      16'he072: dir[1] = 1'b1;
      16'he074: dir[0] = 1'b1;
      16'he075: dir[3] = 1'b1;
      default:  dir    = 4'b0;
    endcase
  end

  assign {up, left, down, right} = dir;

endmodule
