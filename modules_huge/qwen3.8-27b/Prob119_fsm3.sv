module RefModule (
  input clk,
  input in,
  input areset,
  output out
);

  localparam [1:0] S0 = 2'b00;
  localparam [1:0] S1 = 2'b01;
  localparam [1:0] S2 = 2'b10;
  localparam [1:0] S3 = 2'b11;

  reg [1:0] cur;
  reg [1:0] nxt;

  always_comb begin
    case (cur)
      S0: nxt = in ? S1 : S0;
      S1: nxt = in ? S1 : S2;
      S2: nxt = in ? S3 : S0;
      S3: nxt = in ? S1 : S2;
      default: nxt = S0;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= S0;
    else
      cur <= nxt;
  end

  assign out = (cur == S3);

endmodule
