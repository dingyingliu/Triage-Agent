module RefModule (
  input clk,
  input in,
  input reset,
  output out
);

  localparam S0=2'd0, S1=2'd1, S2=2'd2, S3=2'd3;
  wire [1:0] curr;
  wire [1:0] nxt;
  reg [1:0] hist;
  reg [1:0] mem;

  assign curr = mem;

  assign nxt =
      (curr==S0) ? (in ? S1 : S0) :
      (curr==S1) ? (in ? S1 : S2) :
      (curr==S2) ? (in ? S3 : S0) :
                    (in ? S1 : S2);

  always @(posedge clk) begin
    if (reset) mem <= S0;
    else mem <= nxt;
  end

  assign out = (mem==S3) ? 1'b1 : 1'b0;

endmodule
