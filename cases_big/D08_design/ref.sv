
module ref_block1 (
  input clk,
  input in,
  input areset,
  output out
);

  parameter A=0, B=1, C=2, D=3;
  reg [1:0] state;
  reg [1:0] next;

  always_comb begin
  case (state)
    A: next = in ? B : A;
    B: next = in ? B : C;
    C: next = in ? D : A;
    D: next = in ? B : C;
  endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= A;
      else state <= next;
  end

  assign out = (state==D);

endmodule



module ref_block2 (
  input clk,
  input x,
  output z
);

  reg [2:0] s = 0;

  always @(posedge clk) begin
    s <= { s[2] ^ x, ~s[1] & x, ~s[0] | x };
  end

  assign z = ~|s;

endmodule



module ref_block3 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  input dig,
  output walk_left,
  output walk_right,
  output aaah,
  output digging
);

  parameter WL=0, WR=1, FALLL=2, FALLR=3, DIGL=4, DIGR=5;
  reg [2:0] state;
  reg [2:0] next;

  always_comb begin
    case (state)
      WL: if (!ground) next = FALLL;
        else if (dig) next = DIGL;
        else if (bump_left) next = WR;
        else next = WL;
      WR:
        if (!ground) next = FALLR;
        else if (dig) next = DIGR;
        else if (bump_right) next = WL;
        else next = WR;
      FALLL: next = ground ? WL : FALLL;
      FALLR: next = ground ? WR : FALLR;
      DIGL: next = ground ? DIGL : FALLL;
      DIGR: next = ground ? DIGR : FALLR;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);
  assign aaah = (state == FALLL) || (state == FALLR);
  assign digging = (state == DIGL) || (state == DIGR);

endmodule



module ref_block4 (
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



module ref_block5 (
  input [2:0] sel,
  input [3:0] data0,
  input [3:0] data1,
  input [3:0] data2,
  input [3:0] data3,
  input [3:0] data4,
  input [3:0] data5,
  output reg [3:0] out
);

  always @(*) begin
    case (sel)
      3'h0: out = data0;
      3'h1: out = data1;
      3'h2: out = data2;
      3'h3: out = data3;
      3'h4: out = data4;
      3'h5: out = data5;
      default: out = 4'b0;
    endcase
  end

endmodule



module ref_block6 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block7 (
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



module ref_block8 (
  input clk,
  input reset,
  output reg [3:0] q
);

  always @(posedge clk)
    if (reset)
      q <= 0;
    else
      q <= q+1;

endmodule



module ref_block9 (
  input clk,
  input a,
  input b,
  output out_assign,
  output reg out_always_comb,
  output reg out_always_ff
);

  assign out_assign = a ^ b;
  always @(*) out_always_comb = a ^ b;
  always @(posedge clk) out_always_ff <= a ^ b;

endmodule



module ref_block10 (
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



module ref_block11 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block12 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block13 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(posedge clk)
    if (reset)
      q <= 0;
    else
      q <= d;

endmodule



module ref_block14 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block15 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  input ground,
  input dig,
  output walk_left,
  output walk_right,
  output aaah,
  output digging
);

  parameter WL=0, WR=1, FALLL=2, FALLR=3, DIGL=4, DIGR=5, DEAD=6;
  reg [2:0] state;
  reg [2:0] next;

  reg [4:0] fall_counter;

  always_comb begin
    case (state)
      WL: if (!ground) next = FALLL;
        else if (dig) next = DIGL;
        else if (bump_left) next = WR;
        else next = WL;
      WR:
        if (!ground) next = FALLR;
        else if (dig) next = DIGR;
        else if (bump_right) next = WL;
        else next = WR;
      FALLL: next = ground ? (fall_counter >= 20 ? DEAD : WL) : FALLL;
      FALLR: next = ground ? (fall_counter >= 20 ? DEAD : WR) : FALLR;
      DIGL: next = ground ? DIGL : FALLL;
      DIGR: next = ground ? DIGR : FALLR;
      DEAD: next = DEAD;
    endcase
  end

  always @(posedge clk, posedge areset) begin
    if (areset) state <= WL;
      else state <= next;
  end

  always @(posedge clk) begin
    if (state == FALLL || state == FALLR) begin
      if (fall_counter < 20)
        fall_counter <= fall_counter + 1'b1;
    end
    else
      fall_counter <= 0;
  end

  assign walk_left = (state==WL);
  assign walk_right = (state==WR);
  assign aaah = (state == FALLL) || (state == FALLR);
  assign digging = (state == DIGL) || (state == DIGR);

endmodule



module ref_block16 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule



module ref_block17 (
  input [15:0] a,
  input [15:0] b,
  input [15:0] c,
  input [15:0] d,
  input [15:0] e,
  input [15:0] f,
  input [15:0] g,
  input [15:0] h,
  input [15:0] i,
  input [3:0] sel,
  output logic [15:0] out
);

  always @(*) begin
    out = '1;
    case (sel)
      4'h0: out = a;
      4'h1: out = b;
      4'h2: out = c;
      4'h3: out = d;
      4'h4: out = e;
      4'h5: out = f;
      4'h6: out = g;
      4'h7: out = h;
      4'h8: out = i;
    endcase
  end

endmodule



module ref_block18 (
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

  assign p1y = &{p1a, p1b, p1c} | &{p1d, p1e, p1f};
  assign p2y = &{p2a, p2b} | &{p2c, p2d};

endmodule



module ref_block19 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block20 (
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



module ref_block21 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block22 (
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



module ref_block23 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block24 (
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


module RefModule (
  input clk,
  input reset,
  input block1_in,
  input block3_bump_left,
  input block3_ground,
  input block4_b,
  input [1:0] block5_sel_hi,
  input [2:0] block5_data0_hi,
  input [3:0] block5_data1,
  input [2:0] block5_data2_hi,
  input [2:0] block5_data3_hi,
  input [2:0] block5_data4_hi,
  input [2:0] block5_data5_hi,
  input [27:0] block6_in_hi,
  input block10_x3,
  input [1:0] block12_in_hi,
  input [6:0] block13_d_hi,
  input [7:0] block14_a,
  input block15_ground,
  input block16_a,
  input [14:0] block17_a_hi,
  input [15:0] block17_b,
  input [14:0] block17_c_hi,
  input [14:0] block17_d_hi,
  input [14:0] block17_e_hi,
  input [14:0] block17_f_hi,
  input [13:0] block17_g_hi,
  input [14:0] block17_h_hi,
  input [15:0] block17_i,
  input [2:0] block17_sel_hi,
  input block18_p1b,
  input block18_p1c,
  input block18_p2a,
  input block18_p2d,
  input block19_b,
  input block19_e,
  input [2:0] block21_in_hi,
  input block22_bump_right,
  input [253:0] block23_in_hi,
  input block24_c,
  output block21_out_xor,
  output block22_aaah,
  output block24_out
);

  wire block1_out;
  wire block2_z;
  wire block3_walk_left;
  wire block3_walk_right;
  wire block3_aaah;
  wire block3_digging;
  wire block4_q;
  wire block4_state;
  wire [3:0] block5_out;
  wire [31:0] block6_out;
  wire [1:0] block7_pos;
  wire [3:0] block8_q;
  wire block9_out_assign;
  wire block9_out_always_comb;
  wire block9_out_always_ff;
  wire block10_f;
  wire block11_cout;
  wire block11_sum;
  wire [1:0] block12_out;
  wire [7:0] block13_q;
  wire [7:0] block14_s;
  wire block14_overflow;
  wire block15_walk_left;
  wire block15_walk_right;
  wire block15_aaah;
  wire block15_digging;
  wire block16_out_assign;
  wire block16_out_alwaysblock;
  wire [15:0] block17_out;
  wire block18_p1y;
  wire block18_p2y;
  wire [24:0] block19_out;
  wire block20_walk_left;
  wire block20_walk_right;
  wire block21_out_and;
  wire block21_out_or;
  wire block22_walk_left;
  wire block22_walk_right;
  wire [7:0] block23_out;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .x(block1_out),
    .z(block2_z)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .bump_left(block3_bump_left),
    .bump_right(block2_z),
    .ground(block3_ground),
    .dig(block1_out),
    .walk_left(block3_walk_left),
    .walk_right(block3_walk_right),
    .aaah(block3_aaah),
    .digging(block3_digging)
  );

  ref_block4 u4 (
    .clk(clk),
    .a(block3_walk_left),
    .b(block4_b),
    .q(block4_q),
    .state(block4_state)
  );

  ref_block5 u5 (
    .sel({block5_sel_hi, block3_walk_right}),
    .data0({block5_data0_hi, block3_digging}),
    .data1(block5_data1),
    .data2({block5_data2_hi, block4_state}),
    .data3({block5_data3_hi, block4_q}),
    .data4({block5_data4_hi, block3_aaah}),
    .data5({block5_data5_hi, block4_q}),
    .out(block5_out)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_out}),
    .out(block6_out)
  );

  ref_block7 u7 (
    .in(block6_out[3:0]),
    .pos(block7_pos)
  );

  ref_block8 u8 (
    .clk(clk),
    .reset(reset),
    .q(block8_q)
  );

  ref_block9 u9 (
    .clk(clk),
    .a(block8_q[0]),
    .b(block7_pos[0]),
    .out_assign(block9_out_assign),
    .out_always_comb(block9_out_always_comb),
    .out_always_ff(block9_out_always_ff)
  );

  ref_block10 u10 (
    .x3(block10_x3),
    .x2(block9_out_always_comb),
    .x1(block9_out_always_ff),
    .f(block10_f)
  );

  ref_block11 u11 (
    .a(block9_out_assign),
    .b(block10_f),
    .cin(block7_pos[0]),
    .cout(block11_cout),
    .sum(block11_sum)
  );

  ref_block12 u12 (
    .in({block12_in_hi, block11_cout}),
    .out(block12_out)
  );

  ref_block13 u13 (
    .clk(clk),
    .reset(reset),
    .d({block13_d_hi, block11_sum}),
    .q(block13_q)
  );

  ref_block14 u14 (
    .a(block14_a),
    .b(block13_q),
    .s(block14_s),
    .overflow(block14_overflow)
  );

  ref_block15 u15 (
    .clk(clk),
    .areset(reset),
    .bump_left(block14_overflow),
    .bump_right(block12_out[0]),
    .ground(block15_ground),
    .dig(block14_s[0]),
    .walk_left(block15_walk_left),
    .walk_right(block15_walk_right),
    .aaah(block15_aaah),
    .digging(block15_digging)
  );

  ref_block16 u16 (
    .a(block16_a),
    .b(block15_walk_right),
    .out_assign(block16_out_assign),
    .out_alwaysblock(block16_out_alwaysblock)
  );

  ref_block17 u17 (
    .a({block17_a_hi, block16_out_alwaysblock}),
    .b(block17_b),
    .c({block17_c_hi, block16_out_assign}),
    .d({block17_d_hi, block15_digging}),
    .e({block17_e_hi, block15_walk_left}),
    .f({block17_f_hi, block15_aaah}),
    .g({block17_g_hi, block7_pos}),
    .h({block17_h_hi, block11_cout}),
    .i(block17_i),
    .sel({block17_sel_hi, block9_out_always_comb}),
    .out(block17_out)
  );

  ref_block18 u18 (
    .p1a(block17_out[0]),
    .p1b(block18_p1b),
    .p1c(block18_p1c),
    .p1d(block14_s[0]),
    .p1e(block3_walk_left),
    .p1f(block13_q[0]),
    .p2a(block18_p2a),
    .p2b(block13_q[0]),
    .p2c(block15_digging),
    .p2d(block18_p2d),
    .p1y(block18_p1y),
    .p2y(block18_p2y)
  );

  ref_block19 u19 (
    .a(block18_p2y),
    .b(block19_b),
    .c(block18_p1y),
    .d(block13_q[0]),
    .e(block19_e),
    .out(block19_out)
  );

  ref_block20 u20 (
    .clk(clk),
    .areset(reset),
    .bump_left(block19_out[0]),
    .bump_right(block15_digging),
    .walk_left(block20_walk_left),
    .walk_right(block20_walk_right)
  );

  ref_block21 u21 (
    .in({block21_in_hi, block20_walk_right}),
    .out_and(block21_out_and),
    .out_or(block21_out_or),
    .out_xor(block21_out_xor)
  );

  ref_block22 u22 (
    .clk(clk),
    .areset(reset),
    .bump_left(block20_walk_left),
    .bump_right(block22_bump_right),
    .ground(block21_out_or),
    .walk_left(block22_walk_left),
    .walk_right(block22_walk_right),
    .aaah(block22_aaah)
  );

  ref_block23 u23 (
    .in({block23_in_hi, block22_walk_right}),
    .out(block23_out)
  );

  ref_block24 u24 (
    .a(block21_out_and),
    .b(block23_out[0]),
    .c(block24_c),
    .d(block22_walk_left),
    .out(block24_out)
  );

endmodule
