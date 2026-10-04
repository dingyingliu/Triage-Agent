module RefModule (
  input clk,
  input in,
  input areset,
  output out
);

  localparam S0 = 4'b0001;
  localparam S1 = 4'b0010;
  localparam S2 = 4'b0100;
  localparam S3 = 4'b1000;

  reg [3:0] cur;
  reg [3:0] nxt;

  always @* begin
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

  assign out = cur[3];

endmodule
