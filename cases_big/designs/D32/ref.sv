
module ref_block1 (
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



module ref_block2 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule



module ref_block3 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block7 (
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



module ref_block8 (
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

  assign out_and = a&b;
  assign out_or = a|b;
  assign out_xor = a^b;
  assign out_nand = ~(a&b);
  assign out_nor = ~(a|b);
  assign out_xnor = a^~b;
  assign out_anotb = a & ~b;

endmodule



module ref_block11 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block12 (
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



module ref_block13 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block14 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block15 (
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



module ref_block16 (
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



module ref_block17 (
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



module ref_block18 (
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



module ref_block19 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block20 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block21 (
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



module ref_block22 (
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



module ref_block23 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block24 (
  input [7:0] code,
  output reg [3:0] out,
  output reg valid
);

  // uhh.. make a case statement: maps scancode to 0-9, but accidentally
  // infer a latch? and have one of the entries be wrong? (duplicate
  // case, using different base!)

  always @(*) begin
    out = 0;
    valid = 1;
    case (code)
      8'h45: out = 0;
      8'h16: out = 1;
      8'h1e: out = 2;
      8'h26: out = 3;
      8'h25: out = 4;
      8'h2e: out = 5;
      8'h36: out = 6;
      8'h3d: out = 7;
      8'h3e: out = 8;
      8'h46: out = 9;
      default: valid = 0;
    endcase
  end

endmodule



module ref_block25 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block26 (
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
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule



module ref_block29 (
  input clk,
  input areset,
  input predict_valid,
  input predict_taken,
  output logic [31:0] predict_history,

  input train_mispredicted,
  input train_taken,
  input [31:0] train_history
);

  always@(posedge clk, posedge areset)
    if (areset) begin
      predict_history = 0;
        end  else begin
      if (train_mispredicted)
        predict_history <= {train_history, train_taken};
      else if (predict_valid)
        predict_history <= {predict_history, predict_taken};
    end

endmodule



module ref_block30 (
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



module ref_block31 (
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



module ref_block32 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block33 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block34 (
  input clk,
  input load,
  input [511:0] data,
  output reg [511:0] q
);

  always @(posedge clk) begin
    if (load)
      q <= data;
    else begin
      q <=
      ~((q[$bits(q)-1:1] & q[$bits(q)-1:0] & {q[$bits(q)-2:0], 1'b0}) |
      (~q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) |
      (q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) )
      ;
    end
  end

endmodule



module ref_block35 (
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



module ref_block36 (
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
  input [7:0] block1_in,
  input [253:0] block3_in_hi,
  input [510:0] block4_data_hi,
  input [1015:0] block6_in_hi,
  input [7:0] block6_sel,
  input [98:0] block11_in_hi,
  input [7:0] block12_a,
  input [6:0] block12_b_hi,
  input [6:0] block12_c_hi,
  input [7:0] block12_d,
  input [2:0] block14_in_hi,
  input [1:0] block15_sel_hi,
  input [2:0] block15_data0_hi,
  input [2:0] block15_data1_hi,
  input [2:0] block15_data2_hi,
  input [2:0] block15_data3_hi,
  input [3:0] block15_data4,
  input [2:0] block21_in_hi,
  input [13:0] block22_a_hi,
  input [11:0] block22_b_hi,
  input [15:0] block22_c,
  input [14:0] block22_d_hi,
  input [14:0] block22_e_hi,
  input [14:0] block22_f_hi,
  input [15:0] block22_g,
  input [15:0] block22_h,
  input [15:0] block22_i,
  input [2:0] block22_sel_hi,
  input block23_in3,
  input [6:0] block24_code_hi,
  input [6:0] block25_a_hi,
  input [3:0] block25_b_hi,
  input block26_p1b,
  input block26_p1d,
  input block26_p2c,
  input [98:0] block27_in_hi,
  input block28_B_hi,
  input block29_predict_valid,
  input [31:0] block29_train_history,
  input block31_bump_left,
  input [98:0] block32_in_hi,
  input block34_load,
  input [510:0] block34_data_hi,
  input block36_bump_left,
  output block31_aaah,
  output block36_walk_left,
  output block36_walk_right
);

  wire [2:0] block1_pos;
  wire block2_out_assign;
  wire block2_out_alwaysblock;
  wire [7:0] block3_out;
  wire [511:0] block4_q;
  wire [7:0] block5_q;
  wire [3:0] block6_out;
  wire block7_out;
  wire block8_z;
  wire block9_out;
  wire block10_out_and;
  wire block10_out_or;
  wire block10_out_xor;
  wire block10_out_nand;
  wire block10_out_nor;
  wire block10_out_xnor;
  wire block10_out_anotb;
  wire [99:0] block11_out;
  wire [7:0] block12_min;
  wire block13_cout;
  wire block13_sum;
  wire block14_out_and;
  wire block14_out_or;
  wire block14_out_xor;
  wire [3:0] block15_out;
  wire [3:0] block16_q;
  wire block17_f;
  wire block18_walk_left;
  wire block18_walk_right;
  wire block18_aaah;
  wire block18_digging;
  wire block19_Q;
  wire block20_q;
  wire [1:0] block21_pos;
  wire [15:0] block22_out;
  wire block23_out;
  wire [3:0] block24_out;
  wire block24_valid;
  wire [7:0] block25_s;
  wire block25_overflow;
  wire block26_p1y;
  wire block26_p2y;
  wire [99:0] block27_out_both;
  wire [99:0] block27_out_any;
  wire [99:0] block27_out_different;
  wire block28_z;
  wire [31:0] block29_predict_history;
  wire block30_f;
  wire block31_walk_left;
  wire block31_walk_right;
  wire block32_out_xor;
  wire block33_z;
  wire [511:0] block34_q;
  wire [15:0] block35_q;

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
    .in({block3_in_hi, block2_out_alwaysblock}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .load(block3_out[0]),
    .data({block4_data_hi, block2_out_assign}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .d(block4_q[7:0]),
    .q(block5_q)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_q}),
    .sel(block6_sel),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .in(block6_out[0]),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .x(block7_out),
    .z(block8_z)
  );

  ref_block9 u9 (
    .clk(clk),
    .reset(reset),
    .in(block8_z),
    .out(block9_out)
  );

  ref_block10 u10 (
    .a(block9_out),
    .b(block6_out[0]),
    .out_and(block10_out_and),
    .out_or(block10_out_or),
    .out_xor(block10_out_xor),
    .out_nand(block10_out_nand),
    .out_nor(block10_out_nor),
    .out_xnor(block10_out_xnor),
    .out_anotb(block10_out_anotb)
  );

  ref_block11 u11 (
    .in({block11_in_hi, block10_out_nor}),
    .out(block11_out)
  );

  ref_block12 u12 (
    .a(block12_a),
    .b({block12_b_hi, block10_out_or}),
    .c({block12_c_hi, block10_out_anotb}),
    .d(block12_d),
    .min(block12_min)
  );

  ref_block13 u13 (
    .a(block10_out_xnor),
    .b(block10_out_nand),
    .cin(block10_out_and),
    .cout(block13_cout),
    .sum(block13_sum)
  );

  ref_block14 u14 (
    .in({block14_in_hi, block13_cout}),
    .out_and(block14_out_and),
    .out_or(block14_out_or),
    .out_xor(block14_out_xor)
  );

  ref_block15 u15 (
    .sel({block15_sel_hi, block14_out_or}),
    .data0({block15_data0_hi, block14_out_xor}),
    .data1({block15_data1_hi, block13_sum}),
    .data2({block15_data2_hi, block10_out_xor}),
    .data3({block15_data3_hi, block14_out_and}),
    .data4(block15_data4),
    .data5(block12_min[3:0]),
    .out(block15_out)
  );

  ref_block16 u16 (
    .clk(clk),
    .reset(reset),
    .q(block16_q)
  );

  ref_block17 u17 (
    .x(block15_out),
    .f(block17_f)
  );

  ref_block18 u18 (
    .clk(clk),
    .areset(reset),
    .bump_left(block16_q[0]),
    .bump_right(block17_f),
    .ground(block11_out[0]),
    .dig(block7_out),
    .walk_left(block18_walk_left),
    .walk_right(block18_walk_right),
    .aaah(block18_aaah),
    .digging(block18_digging)
  );

  ref_block19 u19 (
    .clk(clk),
    .j(block18_aaah),
    .k(block18_walk_left),
    .Q(block19_Q)
  );

  ref_block20 u20 (
    .a(block18_walk_right),
    .b(block19_Q),
    .c(block18_digging),
    .d(block10_out_nor),
    .q(block20_q)
  );

  ref_block21 u21 (
    .in({block21_in_hi, block20_q}),
    .pos(block21_pos)
  );

  ref_block22 u22 (
    .a({block22_a_hi, block21_pos}),
    .b({block22_b_hi, block6_out}),
    .c(block22_c),
    .d({block22_d_hi, block18_digging}),
    .e({block22_e_hi, block10_out_and}),
    .f({block22_f_hi, block10_out_or}),
    .g(block22_g),
    .h(block22_h),
    .i(block22_i),
    .sel({block22_sel_hi, block20_q}),
    .out(block22_out)
  );

  ref_block23 u23 (
    .in1(block22_out[0]),
    .in2(block19_Q),
    .in3(block23_in3),
    .out(block23_out)
  );

  ref_block24 u24 (
    .code({block24_code_hi, block23_out}),
    .out(block24_out),
    .valid(block24_valid)
  );

  ref_block25 u25 (
    .a({block25_a_hi, block24_valid}),
    .b({block25_b_hi, block24_out}),
    .s(block25_s),
    .overflow(block25_overflow)
  );

  ref_block26 u26 (
    .p1a(block25_overflow),
    .p1b(block26_p1b),
    .p1c(block25_s[0]),
    .p1d(block26_p1d),
    .p1e(block10_out_nand),
    .p1f(block8_z),
    .p2a(block6_out[0]),
    .p2b(block4_q[0]),
    .p2c(block26_p2c),
    .p2d(block5_q[0]),
    .p1y(block26_p1y),
    .p2y(block26_p2y)
  );

  ref_block27 u27 (
    .in({block27_in_hi, block26_p1y}),
    .out_both(block27_out_both),
    .out_any(block27_out_any),
    .out_different(block27_out_different)
  );

  ref_block28 u28 (
    .A(block27_out_different[1:0]),
    .B({block28_B_hi, block26_p2y}),
    .z(block28_z)
  );

  ref_block29 u29 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block29_predict_valid),
    .predict_taken(block27_out_both[0]),
    .train_mispredicted(block28_z),
    .train_taken(block27_out_any[0]),
    .train_history(block29_train_history),
    .predict_history(block29_predict_history)
  );

  ref_block30 u30 (
    .x3(block29_predict_history[0]),
    .x2(block10_out_nor),
    .x1(block5_q[0]),
    .f(block30_f)
  );

  ref_block31 u31 (
    .clk(clk),
    .areset(reset),
    .bump_left(block31_bump_left),
    .bump_right(block30_f),
    .ground(block11_out[0]),
    .walk_left(block31_walk_left),
    .walk_right(block31_walk_right),
    .aaah(block31_aaah)
  );

  ref_block32 u32 (
    .in({block32_in_hi, block31_walk_left}),
    .out_and(),
    .out_or(),
    .out_xor(block32_out_xor)
  );

  ref_block33 u33 (
    .x(block31_walk_right),
    .y(block32_out_xor),
    .z(block33_z)
  );

  ref_block34 u34 (
    .clk(clk),
    .load(block34_load),
    .data({block34_data_hi, block33_z}),
    .q(block34_q)
  );

  ref_block35 u35 (
    .a(block34_q[2:0]),
    .q(block35_q)
  );

  ref_block36 u36 (
    .clk(clk),
    .areset(reset),
    .bump_left(block36_bump_left),
    .bump_right(block35_q[0]),
    .walk_left(block36_walk_left),
    .walk_right(block36_walk_right)
  );

endmodule
