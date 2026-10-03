
module ref_block1 (
  input [3:0] in,
  output reg [1:0] pos
);

  always @(*) begin
    case (in)
      4'h0: pos = 2'h0;
      4'h1: pos = 2'h0;
      4'h2: pos = 2'h1;
      4'h3: pos = 2'h0;
      4'h4: pos = 2'h2;
      4'h5: pos = 2'h0;
      4'h6: pos = 2'h1;
      4'h7: pos = 2'h0;
      4'h8: pos = 2'h3;
      4'h9: pos = 2'h0;
      4'ha: pos = 2'h1;
      4'hb: pos = 2'h0;
      4'hc: pos = 2'h2;
      4'hd: pos = 2'h0;
      4'he: pos = 2'h1;
      4'hf: pos = 2'h0;
      default: pos = 2'b0;
    endcase
  end

endmodule



module ref_block2 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block3 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block4 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block5 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block6 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  output walk_left,
  output walk_right,
  output aaah
);

  parameter WL=0, WR=1, FALLL=2, FALLR=3;
  reg [1:0] state;
  reg [1:0] next;

  always_comb begin
    case (state)
      WL: next = ground ? (bump_left ? WR : WL) : FALLL;
      WR: next = ground ? (bump_right ? WL: WR) : FALLR;
      FALLL: next = ground ? WL : FALLL;
      FALLR: next = ground ? WR : FALLR;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);
  assign aaah = (state == FALLL) || (state == FALLR);

endmodule



module ref_block7 (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  assign out_or_bitwise = a | b;
  assign out_or_logical = a || b;
  assign out_not = {~b,~a};

endmodule



module ref_block8 (
  input [2:0] a,
  output reg [15:0] q
);

  always @(*)
    case (a)
      0: q = 4658;
      1: q = 44768;
      2: q = 10196;
      3: q = 23054;
      4: q = 8294;
      5: q = 25806;
      6: q = 50470;
      7: q = 12057;
    endcase

endmodule


module RefModule (
  input clk,
  input reset,
  input [3:0] block1_in,
  input [1:0] block2_in_hi,
  input [1:0] block4_in_hi,
  input block5_x,
  input block6_bump_left,
  input [2:0] block7_a,
  input [1:0] block7_b_hi,
  input [1:0] block8_a_hi,
  output block6_aaah,
  output [2:0] block7_out_or_bitwise,
  output block7_out_or_logical,
  output [5:0] block7_out_not,
  output [15:0] block8_q
);

  wire [1:0] block1_pos;
  wire block2_out_and;
  wire block2_out_or;
  wire block2_out_xor;
  wire block3_out;
  wire [1:0] block4_out;
  wire block5_z;
  wire block6_walk_left;
  wire block6_walk_right;

  ref_block1 u1 (
    .in(block1_in),
    .pos(block1_pos)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_pos}),
    .out_and(block2_out_and),
    .out_or(block2_out_or),
    .out_xor(block2_out_xor)
  );

  ref_block3 u3 (
    .a(block2_out_and),
    .b(block2_out_xor),
    .c(block2_out_or),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .x(block5_x),
    .y(block4_out[0]),
    .z(block5_z)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block6_bump_left),
    .bump_right(block5_z),
    .ground(block2_out_xor),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right),
    .aaah(block6_aaah)
  );

  ref_block7 u7 (
    .a(block7_a),
    .b({block7_b_hi, block6_walk_right}),
    .out_or_bitwise(block7_out_or_bitwise),
    .out_or_logical(block7_out_or_logical),
    .out_not(block7_out_not)
  );

  ref_block8 u8 (
    .a({block8_a_hi, block6_walk_left}),
    .q(block8_q)
  );

endmodule
