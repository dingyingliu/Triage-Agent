module RefModule (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  wire [1:0] ns_a, ns_b, ns_c, ns_d;
  wire       sel_a, sel_b, sel_c, sel_d;

  assign ns_a = in ? 2'b01 : 2'b00;
  assign ns_b = in ? 2'b01 : 2'b10;
  assign ns_c = in ? 2'b11 : 2'b00;
  assign ns_d = in ? 2'b01 : 2'b10;

  assign sel_a = (state == 2'b00);
  assign sel_b = (state == 2'b01);
  assign sel_c = (state == 2'b10);
  assign sel_d = (state == 2'b11);

  always_comb begin
    case (1'b1)
      sel_a: next_state = ns_a;
      sel_b: next_state = ns_b;
      sel_c: next_state = ns_c;
      sel_d: next_state = ns_d;
      default: next_state = 2'b00;
    endcase
  end

  assign out = sel_d;

endmodule
