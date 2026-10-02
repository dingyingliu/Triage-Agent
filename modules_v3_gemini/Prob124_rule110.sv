module RefModule (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] l_nbr = {1'b0, q[511:1]};
  wire [511:0] r_nbr = {q[510:0], 1'b0};
  wire [511:0] next_q = (q ^ r_nbr) | (~l_nbr & r_nbr);

  always @(posedge clk) begin
    case (load)
      1'b1: q <= data;
      1'b0: q <= next_q;
    endcase
  end

endmodule
