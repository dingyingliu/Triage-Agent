module RefModule (
  input clk,
  input in,
  input reset,
  output out
);

  localparam S0 = 2'b00, S1 = 2'b01, S2 = 2'b11, S3 = 2'b10;
  reg [1:0] cur;

  always @(posedge clk) begin
    if (reset)
      cur <= S0;
    else begin
      case (cur)
        S0: cur <= in ? S1 : S0;
        S1: cur <= in ? S1 : S2;
        S2: cur <= in ? S3 : S0;
        S3: cur <= in ? S1 : S2;
      endcase
    end
  end

  assign out = cur[1] & ~cur[0];

endmodule
