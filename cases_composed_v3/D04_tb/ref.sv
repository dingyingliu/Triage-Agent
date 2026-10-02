module ref_block1 (
  input [7:0] in,
  output [2:0] pos
);

  assign pos = in[0] ? 3'd0 :
               in[1] ? 3'd1 :
               in[2] ? 3'd2 :
               in[3] ? 3'd3 :
               in[4] ? 3'd4 :
               in[5] ? 3'd5 :
               in[6] ? 3'd6 :
               in[7] ? 3'd7 : 3'd0;

endmodule

module ref_block2 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~a | ~b);

  always @(*) begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block3 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  wire [511:0] shr = {1'b0, q[511:1]};
  wire [511:0] shl = {q[510:0], 1'b0};
  wire [511:0] nxt = shr ^ shl;

  always @(posedge clk) begin
    case (load)
      1'b0: q <= data;
      default: q <= nxt;
    endcase
  end

endmodule

module ref_block4 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  assign out_or_bitwise = ~(~a & ~b);
  assign out_or_logical = (|a) | (|b);
  assign out_not[2:0] = ~a;
  assign out_not[5:3] = ~b;

endmodule

module ref_block5 (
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

module ref_block6 (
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

module ref_block7 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  reg facing_right;

  wire flip = facing_right ? bump_right : bump_left;

  always @(posedge clk or posedge areset) begin
    if (areset)
      facing_right <= 1'b0;
    else
      facing_right <= facing_right ^ flip;
  end

  assign walk_right = facing_right;
  assign walk_left = ~facing_right;

endmodule

module ref_block8 (
  input a,
  input b,
  output out_and,
  output out_or,
  output out_xor,
  output out_nand,
  output out_nor,
  output out_xnor,
  output out_anotb
);

  reg [6:0] r;
  assign {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = r;

  always @* begin
    case ({a, b})
      2'b00: r = 7'b0_0_0_1_1_1_0;
      2'b01: r = 7'b0_1_1_1_0_0_0;
      2'b10: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block9 (
  input [31:0] in,
  output [31:0] out
);

  wire [7:0] b0 = in[7:0];
  wire [7:0] b1 = in[15:8];
  wire [7:0] b2 = in[23:16];
  wire [7:0] b3 = in[31:24];

  assign out[31:24] = b0;
  assign out[23:16] = b1;
  assign out[15:8]  = b2;
  assign out[7:0]   = b3;

endmodule

module RefModule (
  input clk,
  input reset,
  input [7:0] block1_in,
  input block3_load,
  input [510:0] block3_data_hi,
  input [1:0] block4_b_hi,
  input block5_p1b,
  input block5_p1c,
  input block5_p2a,
  input block5_p2b,
  input block7_bump_left,
  input block8_b,
  input [30:0] block9_in_hi,
  output block6_out,
  output block7_walk_left,
  output block8_out_and,
  output block8_out_or,
  output block8_out_nand,
  output block8_out_nor,
  output block8_out_xnor,
  output block8_out_anotb,
  output [31:0] block9_out
);

  wire [2:0] block1_pos;
  wire block2_out_assign;
  wire block2_out_alwaysblock;
  wire [511:0] block3_q;
  wire [2:0] block4_out_or_bitwise;
  wire block4_out_or_logical;
  wire [5:0] block4_out_not;
  wire block5_p1y;
  wire block5_p2y;
  wire block7_walk_right;
  wire block8_out_xor;

  ref_block1 u1 (
    .in(block1_in),
    .pos(block1_pos)
  );

  ref_block2 u2 (
    .a(block1_pos[0]),
    .b(block1_pos[0]),
    .out_assign(block2_out_assign),
    .out_alwaysblock(block2_out_alwaysblock)
  );

  ref_block3 u3 (
    .clk(clk),
    .load(block3_load),
    .data({block3_data_hi, block2_out_assign}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .a(block3_q[2:0]),
    .b({block4_b_hi, block2_out_alwaysblock}),
    .out_or_bitwise(block4_out_or_bitwise),
    .out_or_logical(block4_out_or_logical),
    .out_not(block4_out_not)
  );

  ref_block5 u5 (
    .p1a(block4_out_not[0]),
    .p1b(block5_p1b),
    .p1c(block5_p1c),
    .p1d(block4_out_or_bitwise[0]),
    .p1e(block4_out_or_logical),
    .p1f(block2_out_alwaysblock),
    .p2a(block5_p2a),
    .p2b(block5_p2b),
    .p2c(block2_out_alwaysblock),
    .p2d(block4_out_or_logical),
    .p1y(block5_p1y),
    .p2y(block5_p2y)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .in(block5_p1y),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .bump_left(block7_bump_left),
    .bump_right(block5_p2y),
    .walk_left(block7_walk_left),
    .walk_right(block7_walk_right)
  );

  ref_block8 u8 (
    .a(block7_walk_right),
    .b(block8_b),
    .out_and(block8_out_and),
    .out_or(block8_out_or),
    .out_xor(block8_out_xor),
    .out_nand(block8_out_nand),
    .out_nor(block8_out_nor),
    .out_xnor(block8_out_xnor),
    .out_anotb(block8_out_anotb)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_out_xor}),
    .out(block9_out)
  );

endmodule
