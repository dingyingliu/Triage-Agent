
module ref_block1 (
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



module ref_block2 (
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



module ref_block3 (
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



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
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



module ref_block7 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  parameter BYTE1=0, BYTE2=1, BYTE3=2, DONE=3;
  reg [1:0] state;
  reg [1:0] next;

  wire in3 = in[3];

  always_comb begin
    case (state)
      BYTE1: next = in3 ? BYTE2 : BYTE1;
      BYTE2: next = BYTE3;
      BYTE3: next = DONE;
      DONE: next = in3 ? BYTE2 : BYTE1;
    endcase
  end

  always @(posedge clk) begin
    if (reset) state <= BYTE1;
      else state <= next;
  end

  assign done = (state==DONE);

endmodule



module ref_block8 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block9 (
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



module ref_block10 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block11 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block12 (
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



module ref_block13 (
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



module ref_block14 (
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



module ref_block15 (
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



module ref_block16 (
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



module ref_block17 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block18 (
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



module ref_block19 (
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



module ref_block20 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule



module ref_block21 (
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



module ref_block22 (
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



module ref_block23 (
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



module ref_block24 (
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



module ref_block25 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block26 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block27 (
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



module ref_block28 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block29 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block30 (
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



module ref_block31 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block32 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block33 (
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



module ref_block34 (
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



module ref_block35 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block36 (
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


module RefModule (
  input clk,
  input reset,
  input [2:0] block1_a,
  input [2:0] block1_b,
  input [508:0] block2_data_hi,
  input [31:0] block4_train_history,
  input block6_ground,
  input [6:0] block7_in_hi,
  input [7:0] block8_a,
  input [6:0] block8_b_hi,
  input [1:0] block9_a_hi,
  input block10_in1,
  input block10_in2,
  input block15_a,
  input block15_c,
  input [6:0] block19_a_hi,
  input [7:0] block19_b,
  input [6:0] block19_c_hi,
  input [6:0] block19_d_hi,
  input block20_b,
  input block21_a,
  input block21_b,
  input block21_c,
  input [6:0] block22_d_hi,
  input block25_b,
  input [1:0] block29_in_hi,
  input [5:0] block30_in_hi,
  input [1020:0] block31_in_hi,
  input [6:0] block31_sel_hi,
  input [95:0] block32_in_hi,
  input block33_bump_left,
  input block34_b,
  input block35_c,
  output block33_aaah,
  output block34_out_and,
  output block34_out_xor,
  output block34_out_nor,
  output block34_out_anotb,
  output block36_walk_left,
  output block36_walk_right,
  output block36_aaah
);

  wire [2:0] block1_out_or_bitwise;
  wire block1_out_or_logical;
  wire [5:0] block1_out_not;
  wire [511:0] block2_q;
  wire [1:0] block3_next_state;
  wire block3_out;
  wire [31:0] block4_predict_history;
  wire block5_f;
  wire block6_walk_left;
  wire block6_walk_right;
  wire block6_aaah;
  wire block6_digging;
  wire block7_done;
  wire [7:0] block8_s;
  wire block8_overflow;
  wire [15:0] block9_q;
  wire block10_out;
  wire [7:0] block11_out;
  wire [7:0] block12_q;
  wire [1:0] block13_pos;
  wire block14_z;
  wire block15_out;
  wire block16_out_assign;
  wire block16_out_always_comb;
  wire block16_out_always_ff;
  wire block17_z;
  wire [3:0] block18_q;
  wire [7:0] block19_min;
  wire block20_q;
  wire block21_out;
  wire block21_out_n;
  wire [7:0] block22_q;
  wire [7:0] block23_q;
  wire block24_out;
  wire block25_cout;
  wire block25_sum;
  wire block26_Q;
  wire block27_f;
  wire block28_out;
  wire [1:0] block29_out;
  wire [2:0] block30_pos;
  wire [3:0] block31_out;
  wire [99:0] block32_out;
  wire block33_walk_left;
  wire block33_walk_right;
  wire block33_digging;
  wire block34_out_or;
  wire block34_out_nand;
  wire block34_out_xnor;
  wire block35_out;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .out_or_bitwise(block1_out_or_bitwise),
    .out_or_logical(block1_out_or_logical),
    .out_not(block1_out_not)
  );

  ref_block2 u2 (
    .clk(clk),
    .load(block1_out_or_logical),
    .data({block2_data_hi, block1_out_or_bitwise}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .in(block1_out_not[0]),
    .state(block2_q[1:0]),
    .next_state(block3_next_state),
    .out(block3_out)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block3_next_state[0]),
    .predict_taken(block3_out),
    .train_mispredicted(block1_out_or_bitwise[0]),
    .train_taken(block3_out),
    .train_history(block4_train_history),
    .predict_history(block4_predict_history)
  );

  ref_block5 u5 (
    .x(block4_predict_history[3:0]),
    .f(block5_f)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_f),
    .bump_right(block5_f),
    .ground(block6_ground),
    .dig(block1_out_or_bitwise[0]),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right),
    .aaah(block6_aaah),
    .digging(block6_digging)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .in({block7_in_hi, block6_aaah}),
    .done(block7_done)
  );

  ref_block8 u8 (
    .a(block8_a),
    .b({block8_b_hi, block6_walk_right}),
    .s(block8_s),
    .overflow(block8_overflow)
  );

  ref_block9 u9 (
    .a({block9_a_hi, block6_digging}),
    .q(block9_q)
  );

  ref_block10 u10 (
    .in1(block10_in1),
    .in2(block10_in2),
    .in3(block9_q[0]),
    .out(block10_out)
  );

  ref_block11 u11 (
    .in(block8_s),
    .out(block11_out)
  );

  ref_block12 u12 (
    .clk(clk),
    .reset(reset),
    .d(block11_out),
    .q(block12_q)
  );

  ref_block13 u13 (
    .in(block12_q[3:0]),
    .pos(block13_pos)
  );

  ref_block14 u14 (
    .clk(clk),
    .x(block13_pos[0]),
    .z(block14_z)
  );

  ref_block15 u15 (
    .a(block15_a),
    .b(block8_overflow),
    .c(block15_c),
    .d(block14_z),
    .out(block15_out)
  );

  ref_block16 u16 (
    .clk(clk),
    .a(block10_out),
    .b(block6_walk_left),
    .out_assign(block16_out_assign),
    .out_always_comb(block16_out_always_comb),
    .out_always_ff(block16_out_always_ff)
  );

  ref_block17 u17 (
    .x(block7_done),
    .y(block15_out),
    .z(block17_z)
  );

  ref_block18 u18 (
    .clk(clk),
    .reset(reset),
    .q(block18_q)
  );

  ref_block19 u19 (
    .a({block19_a_hi, block16_out_assign}),
    .b(block19_b),
    .c({block19_c_hi, block16_out_always_ff}),
    .d({block19_d_hi, block16_out_always_comb}),
    .min(block19_min)
  );

  ref_block20 u20 (
    .a(block18_q[0]),
    .b(block20_b),
    .c(block19_min[0]),
    .d(block17_z),
    .q(block20_q)
  );

  ref_block21 u21 (
    .a(block21_a),
    .b(block21_b),
    .c(block21_c),
    .d(block20_q),
    .out(block21_out),
    .out_n(block21_out_n)
  );

  ref_block22 u22 (
    .clk(clk),
    .areset(reset),
    .d({block22_d_hi, block21_out}),
    .q(block22_q)
  );

  ref_block23 u23 (
    .clk(clk),
    .reset(reset),
    .d(block22_q),
    .q(block23_q)
  );

  ref_block24 u24 (
    .clk(clk),
    .reset(reset),
    .in(block23_q[0]),
    .out(block24_out)
  );

  ref_block25 u25 (
    .a(block21_out_n),
    .b(block25_b),
    .cin(block24_out),
    .cout(block25_cout),
    .sum(block25_sum)
  );

  ref_block26 u26 (
    .clk(clk),
    .j(block25_cout),
    .k(block25_sum),
    .Q(block26_Q)
  );

  ref_block27 u27 (
    .x3(block26_Q),
    .x2(block6_walk_left),
    .x1(block6_aaah),
    .f(block27_f)
  );

  ref_block28 u28 (
    .a(block27_f),
    .b(block24_out),
    .c(block1_out_not[0]),
    .out(block28_out)
  );

  ref_block29 u29 (
    .in({block29_in_hi, block28_out}),
    .out(block29_out)
  );

  ref_block30 u30 (
    .in({block30_in_hi, block29_out}),
    .pos(block30_pos)
  );

  ref_block31 u31 (
    .in({block31_in_hi, block30_pos}),
    .sel({block31_sel_hi, block28_out}),
    .out(block31_out)
  );

  ref_block32 u32 (
    .in({block32_in_hi, block31_out}),
    .out(block32_out)
  );

  ref_block33 u33 (
    .clk(clk),
    .areset(reset),
    .bump_left(block33_bump_left),
    .bump_right(block32_out[0]),
    .ground(block16_out_always_ff),
    .dig(block16_out_assign),
    .walk_left(block33_walk_left),
    .walk_right(block33_walk_right),
    .aaah(block33_aaah),
    .digging(block33_digging)
  );

  ref_block34 u34 (
    .a(block33_walk_right),
    .b(block34_b),
    .out_and(block34_out_and),
    .out_or(block34_out_or),
    .out_xor(block34_out_xor),
    .out_nand(block34_out_nand),
    .out_nor(block34_out_nor),
    .out_xnor(block34_out_xnor),
    .out_anotb(block34_out_anotb)
  );

  ref_block35 u35 (
    .a(block33_walk_left),
    .b(block34_out_nand),
    .c(block35_c),
    .d(block34_out_xnor),
    .out(block35_out)
  );

  ref_block36 u36 (
    .clk(clk),
    .areset(reset),
    .bump_left(block34_out_or),
    .bump_right(block35_out),
    .ground(block33_digging),
    .walk_left(block36_walk_left),
    .walk_right(block36_walk_right),
    .aaah(block36_aaah)
  );

endmodule
