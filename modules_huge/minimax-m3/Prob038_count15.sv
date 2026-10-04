module RefModule (
  input clk,
  input reset,
  output [3:0] q
);

  reg [3:0] count;
  reg [3:0] next_count;

  always @(*) begin
    case (count)
      4'd0:    next_count = 4'd1;
      4'd1:    next_count = 4'd2;
      4'd2:    next_count = 4'd3;
      4'd3:    next_count = 4'd4;
      4'd4:    next_count = 4'd5;
      4'd5:    next_count = 4'd6;
      4'd6:    next_count = 4'd7;
      4'd7:    next_count = 4'd8;
      4'd8:    next_count = 4'd9;
      4'd9:    next_count = 4'd10;
      4'd10:   next_count = 4'd11;
      4'd11:   next_count = 4'd12;
      4'd12:   next_count = 4'd13;
      4'd13:   next_count = 4'd14;
      4'd14:   next_count = 4'd15;
      4'd15:   next_count = 4'd0;
      default: next_count = 4'd0;
    endcase
  end

  always @(posedge clk) begin
    if (reset)
      count <= 4'd0;
    else
      count <= next_count;
  end

  assign q = count;

endmodule
