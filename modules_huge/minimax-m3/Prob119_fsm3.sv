module RefModule (
  input clk,
  input in,
  input areset,
  output out
);

  parameter IDLE=2'b00, FIRST=2'b01, SECOND=2'b10, LAST=2'b11;
  reg [1:0] pres;
  reg [1:0] foll;

  always_comb begin
    case (pres)
      IDLE:  foll = in ? FIRST : IDLE;
      FIRST: foll = in ? FIRST : SECOND;
      SECOND: foll = in ? LAST : IDLE;
      LAST:  foll = in ? FIRST : SECOND;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset) pres <= IDLE;
      else pres <= foll;
  end

  assign out = (pres == LAST);

endmodule
