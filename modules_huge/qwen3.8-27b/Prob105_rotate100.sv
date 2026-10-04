module RefModule (
  input clk,
  input load,
  input [1:0] ena,
  input [99:0] data,
  output reg [99:0] q
);

  wire [99:0] rot_r;
  wire [99:0] rot_l;
  wire [99:0] next_val;

  assign rot_r = {q[0], q[99:1]};
  assign rot_l = {q[98:0], q[99]};

  always @(posedge clk) begin
    case (1'b1)
      load:   q <= data;
      (ena == 2'b01): q <= rot_r;
      (ena == 2'b10): q <= rot_l;
      default: q <= q;
    endcase
  end

endmodule
