
module ref_block1 (
  input x3,
  input x2,
  input x1,
  output f
);

  assign f = ( ~x3 & x2 & ~x1 ) |
        ( ~x3 & x2 & x1 ) |
        ( x3 & ~x2 & x1 ) |
        ( x3 & x2 & x1 ) ;

endmodule



module ref_block2 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ~^in;

endmodule



module ref_block3 (
  input [7:0] in,
  output reg [2:0] pos
);

  always @(*) begin
    casez (in)
      default : pos = 2'h0;
      8'bzzzzzzz1: pos = 3'h0;
      8'bzzzzzz1z: pos = 3'h1;
      8'bzzzzz1zz: pos = 3'h2;
      8'bzzzz1zzz: pos = 3'h3;
      8'bzzz1zzzz: pos = 3'h4;
      8'bzz1zzzzz: pos = 3'h5;
      8'bz1zzzzzz: pos = 3'h6;
      8'b1zzzzzzz: pos = 3'h7;
    endcase
  end

endmodule



module ref_block4 (
  input a,
  input b,
  input c,
  input d,
  output reg out
);

  always @(*) begin
    case({a,b,c,d})
      4'h0: out = 0;
      4'h1: out = 1;
      4'h3: out = 0;
      4'h2: out = 1;
      4'h4: out = 1;
      4'h5: out = 0;
      4'h7: out = 1;
      4'h6: out = 0;
      4'hc: out = 0;
      4'hd: out = 1;
      4'hf: out = 0;
      4'he: out = 1;
      4'h8: out = 1;
      4'h9: out = 0;
      4'hb: out = 1;
      4'ha: out = 0;
    endcase
  end

endmodule



module ref_block5 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule



module ref_block6 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output reg [7:0] min
);

  always_comb begin
    min = a;
    if (min > b) min = b;
    if (min > c) min = c;
    if (min > d) min = d;
  end

endmodule



module ref_block7 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block8 (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg c;
  always @(posedge clk)
    c <= a&b | a&c | b&c;

  assign q = a^b^c;
  assign state = c;

endmodule



module ref_block9 (
  input [3:0] x,
  output logic f
);

  always_comb begin
    case (x)
      4'h0: f = 1;
      4'h1: f = 1;
      4'h2: f = 0;
      4'h3: f = 0;
      4'h4: f = 1;
      4'h5: f = 1;
      4'h6: f = 1;
      4'h7: f = 0;
      4'h8: f = 0;
      4'h9: f = 0;
      4'ha: f = 0;
      4'hb: f = 0;
      4'hc: f = 1;
      4'hd: f = 0;
      4'he: f = 1;
      4'hf: f = 1;
    endcase
  end

endmodule



module ref_block10 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  parameter WL=0, WR=1;
  reg state;
  reg next;

  always_comb begin
    case (state)
      WL: next = bump_left ? WR : WL;
      WR: next = bump_right ? WL: WR;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);

endmodule



module ref_block11 (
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



module ref_block12 (
  input in,
  input [1:0] state,
  output reg [1:0] next_state,
  output out
);

  parameter A=0, B=1, C=2, D=3;

  always_comb begin
    case (state)
      A: next_state = in ? B : A;
      B: next_state = in ? B : C;
      C: next_state = in ? D : A;
      D: next_state = in ? B : C;
    endcase
  end

  assign out = (state==D);

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_x3,
  input block1_x2,
  input block1_x1,
  input [98:0] block2_in_hi,
  input [6:0] block3_in_hi,
  input block4_c,
  input [6:0] block6_a_hi,
  input [6:0] block6_b_hi,
  input [7:0] block6_c,
  input [7:0] block6_d,
  input [6:0] block7_b_hi,
  input [2:0] block9_x_hi,
  input [1:0] block11_a_hi,
  input block12_state_hi,
  output [1:0] block12_next_state,
  output block12_out
);

  wire block1_f;
  wire block2_out_xor;
  wire [2:0] block3_pos;
  wire block4_out;
  wire block5_out_assign;
  wire block5_out_alwaysblock;
  wire [7:0] block6_min;
  wire [7:0] block7_s;
  wire block7_overflow;
  wire block8_q;
  wire block8_state;
  wire block9_f;
  wire block10_walk_left;
  wire block10_walk_right;
  wire [15:0] block11_q;

  ref_block1 u1 (
    .x3(block1_x3),
    .x2(block1_x2),
    .x1(block1_x1),
    .f(block1_f)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_f}),
    .out_and(),
    .out_or(),
    .out_xor(block2_out_xor)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out_xor}),
    .pos(block3_pos)
  );

  ref_block4 u4 (
    .a(block3_pos[0]),
    .b(block1_f),
    .c(block4_c),
    .d(block2_out_xor),
    .out(block4_out)
  );

  ref_block5 u5 (
    .a(block4_out),
    .b(block3_pos[0]),
    .out_assign(block5_out_assign),
    .out_alwaysblock(block5_out_alwaysblock)
  );

  ref_block6 u6 (
    .a({block6_a_hi, block5_out_alwaysblock}),
    .b({block6_b_hi, block5_out_assign}),
    .c(block6_c),
    .d(block6_d),
    .min(block6_min)
  );

  ref_block7 u7 (
    .a(block6_min),
    .b({block7_b_hi, block1_f}),
    .s(block7_s),
    .overflow(block7_overflow)
  );

  ref_block8 u8 (
    .clk(clk),
    .a(block7_s[0]),
    .b(block7_overflow),
    .q(block8_q),
    .state(block8_state)
  );

  ref_block9 u9 (
    .x({block9_x_hi, block8_q}),
    .f(block9_f)
  );

  ref_block10 u10 (
    .clk(clk),
    .areset(reset),
    .bump_left(block8_state),
    .bump_right(block9_f),
    .walk_left(block10_walk_left),
    .walk_right(block10_walk_right)
  );

  ref_block11 u11 (
    .a({block11_a_hi, block10_walk_right}),
    .q(block11_q)
  );

  ref_block12 u12 (
    .in(block11_q[0]),
    .state({block12_state_hi, block10_walk_left}),
    .next_state(block12_next_state),
    .out(block12_out)
  );

endmodule
