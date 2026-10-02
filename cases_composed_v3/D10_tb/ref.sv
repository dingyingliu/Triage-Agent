module ref_block1 (
  input clk,
  input in,
  input reset,
  output out
);

  reg [1:0] cur = 2'd0;
  reg [1:0] nxt;

  always @* begin
    case ({cur, in})
      3'b000: nxt = 2'd0;
      3'b001: nxt = 2'd1;
      3'b010: nxt = 2'd2;
      3'b011: nxt = 2'd1;
      3'b100: nxt = 2'd0;
      3'b101: nxt = 2'd3;
      3'b110: nxt = 2'd2;
      3'b111: nxt = 2'd1;
    endcase
  end

  always @(posedge clk) begin
    cur <= reset ? 2'd0 : nxt;
  end

  assign out = &cur;

endmodule

module ref_block2 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire [3:0] vec = {a, b, c, d};
  reg res;

  always @* begin
    case (vec)
      4'b0000, 4'b0011, 4'b0101, 4'b0110,
      4'b1001, 4'b1010, 4'b1100, 4'b1111: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign q = ~res;

endmodule

module ref_block3 (
  input p1a,
  input p1b,
  input p1c,
  input p1d,
  input p1e,
  input p1f,
  output p1y,
  input p2a,
  input p2b,
  input p2c,
  input p2d,
  output p2y
);

  wire t_abc = p1a & p1b & p1c;
  wire t_def = p1d & p1e & p1f;
  wire t_ab = p2a & p2b;
  wire t_cd = p2c & p2d;

  assign p1y = ~(~t_abc & ~t_def);
  assign p2y = ~(~t_ab & ~t_cd);

endmodule

module ref_block4 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'b00: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block5 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] lft = {1'b0, q[511:1]};
  wire [511:0] rgt = {q[510:0], 1'b0};
  wire [511:0] nxt = ~((lft & q & rgt) | (~q & ~rgt));

  always @(posedge clk) begin
    q <= load ? data : nxt;
  end

endmodule

module ref_block6 (
  input [2:0] in,
  output [1:0] out
);

  reg [1:0] result;

  always @* begin
    case (in)
      3'b000: result = 2'd0;
      3'b001: result = 2'd1;
      3'b010: result = 2'd1;
      3'b100: result = 2'd1;
      3'b011: result = 2'd2;
      3'b101: result = 2'd2;
      3'b110: result = 2'd2;
      default: result = 2'd2;
    endcase
  end

  assign out = result;

endmodule

module ref_block7 (
  input a,
  input b,
  input c,
  output out
);

  wire [2:0] packed_in = {a, b, c};
  reg res;

  always @* begin
    case (packed_in)
      3'b000: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign out = res;

endmodule

module ref_block8 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always @* begin
    case ({state, in})
      3'b000: next_state = 2'd0;
      3'b001: next_state = 2'd1;
      3'b010: next_state = 2'd2;
      3'b011: next_state = 2'd1;
      3'b100: next_state = 2'd0;
      3'b101: next_state = 2'd3;
      3'b110: next_state = 2'd2;
      3'b111: next_state = 2'd1;
    endcase
  end

  assign out = &state;

endmodule

module RefModule (
  input clk,
  input reset,
  input block1_in,
  input block2_a,
  input block3_p1c,
  input block3_p2a,
  input block3_p2b,
  input block3_p2d,
  input [510:0] block5_data_hi,
  input block7_c,
  input block8_state_hi,
  output [1:0] block8_next_state,
  output block8_out
);

  wire block1_out;
  wire block2_q;
  wire block3_p1y;
  wire block3_p2y;
  wire block4_Q;
  wire [511:0] block5_q;
  wire [1:0] block6_out;
  wire block7_out;

  ref_block1 u1 (
    .clk(clk),
    .reset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block2_a),
    .b(block1_out),
    .c(block1_out),
    .d(block1_out),
    .q(block2_q)
  );

  ref_block3 u3 (
    .p1a(block2_q),
    .p1b(block2_q),
    .p1c(block3_p1c),
    .p1d(block2_q),
    .p1e(block1_out),
    .p1f(block2_q),
    .p2a(block3_p2a),
    .p2b(block3_p2b),
    .p2c(block2_q),
    .p2d(block3_p2d),
    .p1y(block3_p1y),
    .p2y(block3_p2y)
  );

  ref_block4 u4 (
    .clk(clk),
    .j(block3_p2y),
    .k(block3_p1y),
    .Q(block4_Q)
  );

  ref_block5 u5 (
    .clk(clk),
    .load(block4_Q),
    .data({block5_data_hi, block1_out}),
    .q(block5_q)
  );

  ref_block6 u6 (
    .in(block5_q[2:0]),
    .out(block6_out)
  );

  ref_block7 u7 (
    .a(block6_out[0]),
    .b(block2_q),
    .c(block7_c),
    .out(block7_out)
  );

  ref_block8 u8 (
    .in(block7_out),
    .state({block8_state_hi, block1_out}),
    .next_state(block8_next_state),
    .out(block8_out)
  );

endmodule
