
module ref_block1 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  always @(negedge clk)
    if (reset)
      q <= 8'h34;
    else
      q <= d;

endmodule



module ref_block2 (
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



module ref_block3 (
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
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire w1, w2;
  assign w1 = a&b;
  assign w2 = c&d;
  assign out = w1|w2;
  assign out_n = ~out;

endmodule



module ref_block7 (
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



module ref_block8 (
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



module ref_block9 (
  input clk,
  input in,
  input reset,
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

  always @(posedge clk) begin
    if (reset) state <= A;
      else state <= next;
  end

  assign out = (state==D);

endmodule



module ref_block10 (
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



module ref_block11 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block12 (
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



module ref_block13 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block14 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block15 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block16 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block17 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block18 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else begin
      q <= q[$bits(q)-1:1] ^ {q[$bits(q)-2:0], 1'b0} ;
    end
  end

endmodule



module ref_block19 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule



module ref_block20 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block21 (
  input clk,
  input [7:0] d,
  input areset,
  output reg [7:0] q
);

  always @(posedge clk, posedge areset)
    if (areset)
      q <= 0;
    else
      q <= d;

endmodule



module ref_block22 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block23 (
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



module ref_block24 (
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



module ref_block25 (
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



module ref_block26 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block27 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block28 (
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


module RefModule (
  input clk,
  input reset,
  input [7:0] block1_d,
  input [6:0] block3_d_hi,
  input block4_a,
  input [2:0] block5_in_hi,
  input block6_a,
  input [14:0] block7_a_hi,
  input [15:0] block7_b,
  input [14:0] block7_c_hi,
  input [14:0] block7_d_hi,
  input [14:0] block7_e_hi,
  input [14:0] block7_f_hi,
  input [14:0] block7_g_hi,
  input [14:0] block7_h_hi,
  input [15:0] block7_i,
  input [2:0] block7_sel_hi,
  input block8_ground,
  input block10_ground,
  input [1:0] block11_in_hi,
  input [30:0] block13_in_hi,
  input [222:0] block15_in_hi,
  input block16_in2,
  input block16_in3,
  input block17_a,
  input block17_b,
  input [511:0] block18_data,
  input block19_a,
  input [6:0] block21_d_hi,
  input block23_b,
  input block24_p1a,
  input block24_p1d,
  input block24_p1e,
  input block24_p1f,
  input block24_p2c,
  input [6:0] block25_in_hi,
  input [98:0] block26_in_hi,
  input [96:0] block27_in_hi,
  input block28_bump_left,
  output [99:0] block27_out_both,
  output [99:0] block27_out_any,
  output [99:0] block27_out_different,
  output block28_walk_left,
  output block28_walk_right
);

  wire [7:0] block1_q;
  wire block2_out;
  wire [7:0] block3_q;
  wire block4_q;
  wire block4_state;
  wire block5_out_and;
  wire block5_out_or;
  wire block5_out_xor;
  wire block6_out;
  wire block6_out_n;
  wire [15:0] block7_out;
  wire block8_walk_left;
  wire block8_walk_right;
  wire block8_aaah;
  wire block8_digging;
  wire block9_out;
  wire block10_walk_left;
  wire block10_walk_right;
  wire block10_aaah;
  wire block10_digging;
  wire [1:0] block11_out;
  wire block12_z;
  wire [31:0] block13_out;
  wire block14_Q;
  wire [7:0] block15_out;
  wire block16_out;
  wire block17_cout;
  wire block17_sum;
  wire [511:0] block18_q;
  wire block19_out_assign;
  wire block19_out_alwaysblock;
  wire block20_out;
  wire [7:0] block21_q;
  wire [7:0] block22_out;
  wire block23_out_assign;
  wire block23_out_always_comb;
  wire block23_out_always_ff;
  wire block24_p1y;
  wire block24_p2y;
  wire [2:0] block25_pos;
  wire [99:0] block26_out;

  ref_block1 u1 (
    .clk(clk),
    .reset(reset),
    .d(block1_d),
    .q(block1_q)
  );

  ref_block2 u2 (
    .clk(clk),
    .areset(reset),
    .in(block1_q[0]),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .reset(reset),
    .d({block3_d_hi, block2_out}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .clk(clk),
    .a(block4_a),
    .b(block3_q[0]),
    .q(block4_q),
    .state(block4_state)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block4_q}),
    .out_and(block5_out_and),
    .out_or(block5_out_or),
    .out_xor(block5_out_xor)
  );

  ref_block6 u6 (
    .a(block6_a),
    .b(block5_out_and),
    .c(block5_out_xor),
    .d(block5_out_or),
    .out(block6_out),
    .out_n(block6_out_n)
  );

  ref_block7 u7 (
    .a({block7_a_hi, block6_out}),
    .b(block7_b),
    .c({block7_c_hi, block6_out_n}),
    .d({block7_d_hi, block4_state}),
    .e({block7_e_hi, block5_out_or}),
    .f({block7_f_hi, block6_out_n}),
    .g({block7_g_hi, block6_out}),
    .h({block7_h_hi, block2_out}),
    .i(block7_i),
    .sel({block7_sel_hi, block5_out_xor}),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .bump_left(block7_out[0]),
    .bump_right(block4_state),
    .ground(block8_ground),
    .dig(block4_state),
    .walk_left(block8_walk_left),
    .walk_right(block8_walk_right),
    .aaah(block8_aaah),
    .digging(block8_digging)
  );

  ref_block9 u9 (
    .clk(clk),
    .reset(reset),
    .in(block8_walk_left),
    .out(block9_out)
  );

  ref_block10 u10 (
    .clk(clk),
    .areset(reset),
    .bump_left(block8_walk_right),
    .bump_right(block8_digging),
    .ground(block10_ground),
    .dig(block8_aaah),
    .walk_left(block10_walk_left),
    .walk_right(block10_walk_right),
    .aaah(block10_aaah),
    .digging(block10_digging)
  );

  ref_block11 u11 (
    .in({block11_in_hi, block10_walk_left}),
    .out(block11_out)
  );

  ref_block12 u12 (
    .clk(clk),
    .x(block11_out[0]),
    .z(block12_z)
  );

  ref_block13 u13 (
    .in({block13_in_hi, block10_digging}),
    .out(block13_out)
  );

  ref_block14 u14 (
    .clk(clk),
    .j(block10_aaah),
    .k(block10_walk_right),
    .Q(block14_Q)
  );

  ref_block15 u15 (
    .in({block15_in_hi, block13_out}),
    .out(block15_out)
  );

  ref_block16 u16 (
    .in1(block9_out),
    .in2(block16_in2),
    .in3(block16_in3),
    .out(block16_out)
  );

  ref_block17 u17 (
    .a(block17_a),
    .b(block17_b),
    .cin(block16_out),
    .cout(block17_cout),
    .sum(block17_sum)
  );

  ref_block18 u18 (
    .clk(clk),
    .load(block17_sum),
    .data(block18_data),
    .q(block18_q)
  );

  ref_block19 u19 (
    .a(block19_a),
    .b(block12_z),
    .out_assign(block19_out_assign),
    .out_alwaysblock(block19_out_alwaysblock)
  );

  ref_block20 u20 (
    .a(block14_Q),
    .b(block15_out[0]),
    .c(block19_out_assign),
    .d(block17_cout),
    .out(block20_out)
  );

  ref_block21 u21 (
    .clk(clk),
    .areset(reset),
    .d({block21_d_hi, block20_out}),
    .q(block21_q)
  );

  ref_block22 u22 (
    .in(block21_q),
    .out(block22_out)
  );

  ref_block23 u23 (
    .clk(clk),
    .a(block22_out[0]),
    .b(block23_b),
    .out_assign(block23_out_assign),
    .out_always_comb(block23_out_always_comb),
    .out_always_ff(block23_out_always_ff)
  );

  ref_block24 u24 (
    .p1a(block24_p1a),
    .p1b(block23_out_always_ff),
    .p1c(block23_out_assign),
    .p1d(block24_p1d),
    .p1e(block24_p1e),
    .p1f(block24_p1f),
    .p2a(block19_out_alwaysblock),
    .p2b(block23_out_always_comb),
    .p2c(block24_p2c),
    .p2d(block18_q[0]),
    .p1y(block24_p1y),
    .p2y(block24_p2y)
  );

  ref_block25 u25 (
    .in({block25_in_hi, block24_p2y}),
    .pos(block25_pos)
  );

  ref_block26 u26 (
    .in({block26_in_hi, block24_p1y}),
    .out(block26_out)
  );

  ref_block27 u27 (
    .in({block27_in_hi, block25_pos}),
    .out_both(block27_out_both),
    .out_any(block27_out_any),
    .out_different(block27_out_different)
  );

  ref_block28 u28 (
    .clk(clk),
    .areset(reset),
    .bump_left(block28_bump_left),
    .bump_right(block26_out[0]),
    .walk_left(block28_walk_left),
    .walk_right(block28_walk_right)
  );

endmodule
