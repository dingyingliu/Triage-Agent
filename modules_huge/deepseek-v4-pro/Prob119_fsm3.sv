module RefModule (
  input  clk,
  input  in,
  input  areset,
  output out
);

  reg [1:0] current_state;
  reg [1:0] next_state;

  localparam ST_A = 2'b00;
  localparam ST_B = 2'b01;
  localparam ST_C = 2'b10;
  localparam ST_D = 2'b11;

  always_comb begin
    case (current_state)
      ST_A: next_state = in ? ST_B : ST_A;
      ST_B: next_state = in ? ST_B : ST_C;
      ST_C: next_state = in ? ST_D : ST_A;
      ST_D: next_state = in ? ST_B : ST_C;
      default: next_state = ST_A;
    endcase
  end

  always @(posedge clk or posedge areset) begin
    if (areset)
      current_state <= ST_A;
    else
      current_state <= next_state;
  end

  assign out = (current_state == ST_D);

endmodule
