
module ref_block1 (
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



module ref_block2 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block3 (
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
  input [99:0] in,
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
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block7 (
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



module ref_block8 (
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



module ref_block9 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block10 (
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



module ref_block11 (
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



module ref_block12 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block13 (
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



module ref_block14 (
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



module ref_block15 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block16 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block17 (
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



module ref_block18 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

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
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block21 (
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



module ref_block22 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule



module ref_block23 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block24 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block25 (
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



module ref_block28 (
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



module ref_block29 (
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



module ref_block30 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block31 (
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



module ref_block32 (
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



module ref_block33 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block34 (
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



module ref_block35 (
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



module ref_block36 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_in,
  input [1:0] block1_state,
  input block2_b,
  input block2_c,
  input block3_a,
  input block4_load,
  input [509:0] block4_data_hi,
  input [98:0] block5_in_hi,
  input block6_a,
  input block6_c,
  input [6:0] block8_in_hi,
  input [1:0] block9_in_hi,
  input [1:0] block13_a_hi,
  input [6:0] block14_a_hi,
  input [6:0] block14_c_hi,
  input [7:0] block14_d,
  input [1023:0] block16_in,
  input block17_b,
  input [98:0] block18_in_hi,
  input block19_a,
  input [2:0] block20_in_hi,
  input [2:0] block21_data0_hi,
  input [2:0] block21_data2_hi,
  input [3:0] block21_data3,
  input [2:0] block21_data4_hi,
  input [3:0] block21_data5,
  input block22_A_hi,
  input [30:0] block24_in_hi,
  input [479:0] block25_data_hi,
  input block27_predict_valid,
  input block27_predict_taken,
  input block27_train_taken,
  input [29:0] block27_train_history_hi,
  input [6:0] block30_in_hi,
  input block33_in1,
  input block33_in2,
  input [2:0] block34_in_hi,
  input block35_bump_left,
  input [6:0] block36_a_hi,
  input [6:0] block36_b_hi,
  output [7:0] block31_q,
  output block35_walk_left,
  output block35_aaah,
  output [7:0] block36_s,
  output block36_overflow
);

  wire [1:0] block1_next_state;
  wire block1_out;
  wire block2_out;
  wire block3_out_and;
  wire block3_out_or;
  wire block3_out_xor;
  wire block3_out_nand;
  wire block3_out_nor;
  wire block3_out_xnor;
  wire block3_out_anotb;
  wire [511:0] block4_q;
  wire block5_out_xor;
  wire block6_out;
  wire block7_z;
  wire block8_done;
  wire [1:0] block9_out;
  wire block10_p1y;
  wire block10_p2y;
  wire [3:0] block11_q;
  wire block12_cout;
  wire block12_sum;
  wire [15:0] block13_q;
  wire [7:0] block14_min;
  wire [7:0] block15_out;
  wire [3:0] block16_out;
  wire block17_out_assign;
  wire block17_out_always_comb;
  wire block17_out_always_ff;
  wire [99:0] block18_out_both;
  wire [99:0] block18_out_any;
  wire [99:0] block18_out_different;
  wire block19_out_assign;
  wire block19_out_alwaysblock;
  wire block20_out_and;
  wire block20_out_or;
  wire block20_out_xor;
  wire [3:0] block21_out;
  wire block22_z;
  wire [99:0] block23_out;
  wire [31:0] block24_out;
  wire [511:0] block25_q;
  wire block26_Q;
  wire [31:0] block27_predict_history;
  wire [7:0] block28_q;
  wire block29_walk_left;
  wire block29_walk_right;
  wire block29_aaah;
  wire block29_digging;
  wire [31:0] block30_out;
  wire block32_out;
  wire block33_out;
  wire [1:0] block34_pos;
  wire block35_walk_right;
  wire block35_digging;

  ref_block1 u1 (
    .in(block1_in),
    .state(block1_state),
    .next_state(block1_next_state),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block1_out),
    .b(block2_b),
    .c(block2_c),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block3_a),
    .b(block2_out),
    .out_and(block3_out_and),
    .out_or(block3_out_or),
    .out_xor(block3_out_xor),
    .out_nand(block3_out_nand),
    .out_nor(block3_out_nor),
    .out_xnor(block3_out_xnor),
    .out_anotb(block3_out_anotb)
  );

  ref_block4 u4 (
    .clk(clk),
    .load(block4_load),
    .data({block4_data_hi, block1_next_state}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block3_out_xnor}),
    .out_and(),
    .out_or(),
    .out_xor(block5_out_xor)
  );

  ref_block6 u6 (
    .a(block6_a),
    .b(block3_out_or),
    .c(block6_c),
    .d(block3_out_nor),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .x(block3_out_anotb),
    .z(block7_z)
  );

  ref_block8 u8 (
    .clk(clk),
    .reset(reset),
    .in({block8_in_hi, block6_out}),
    .done(block8_done)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_done}),
    .out(block9_out)
  );

  ref_block10 u10 (
    .p1a(block7_z),
    .p1b(block9_out[0]),
    .p1c(block4_q[0]),
    .p1d(block3_out_nand),
    .p1e(block3_out_and),
    .p1f(block5_out_xor),
    .p2a(block3_out_xor),
    .p2b(block2_out),
    .p2c(block3_out_nand),
    .p2d(block4_q[0]),
    .p1y(block10_p1y),
    .p2y(block10_p2y)
  );

  ref_block11 u11 (
    .clk(clk),
    .reset(reset),
    .q(block11_q)
  );

  ref_block12 u12 (
    .a(block11_q[0]),
    .b(block10_p2y),
    .cin(block10_p1y),
    .cout(block12_cout),
    .sum(block12_sum)
  );

  ref_block13 u13 (
    .a({block13_a_hi, block12_cout}),
    .q(block13_q)
  );

  ref_block14 u14 (
    .a({block14_a_hi, block12_sum}),
    .b(block13_q[7:0]),
    .c({block14_c_hi, block3_out_nand}),
    .d(block14_d),
    .min(block14_min)
  );

  ref_block15 u15 (
    .in(block14_min),
    .out(block15_out)
  );

  ref_block16 u16 (
    .in(block16_in),
    .sel(block15_out),
    .out(block16_out)
  );

  ref_block17 u17 (
    .clk(clk),
    .a(block16_out[0]),
    .b(block17_b),
    .out_assign(block17_out_assign),
    .out_always_comb(block17_out_always_comb),
    .out_always_ff(block17_out_always_ff)
  );

  ref_block18 u18 (
    .in({block18_in_hi, block17_out_assign}),
    .out_both(block18_out_both),
    .out_any(block18_out_any),
    .out_different(block18_out_different)
  );

  ref_block19 u19 (
    .a(block19_a),
    .b(block17_out_always_comb),
    .out_assign(block19_out_assign),
    .out_alwaysblock(block19_out_alwaysblock)
  );

  ref_block20 u20 (
    .in({block20_in_hi, block19_out_alwaysblock}),
    .out_and(block20_out_and),
    .out_or(block20_out_or),
    .out_xor(block20_out_xor)
  );

  ref_block21 u21 (
    .sel(block18_out_different[2:0]),
    .data0({block21_data0_hi, block20_out_xor}),
    .data1(block18_out_both[3:0]),
    .data2({block21_data2_hi, block20_out_and}),
    .data3(block21_data3),
    .data4({block21_data4_hi, block19_out_assign}),
    .data5(block21_data5),
    .out(block21_out)
  );

  ref_block22 u22 (
    .A({block22_A_hi, block17_out_always_ff}),
    .B(block21_out[1:0]),
    .z(block22_z)
  );

  ref_block23 u23 (
    .in(block18_out_any),
    .out(block23_out)
  );

  ref_block24 u24 (
    .in({block24_in_hi, block20_out_or}),
    .out(block24_out)
  );

  ref_block25 u25 (
    .clk(clk),
    .load(block22_z),
    .data({block25_data_hi, block24_out}),
    .q(block25_q)
  );

  ref_block26 u26 (
    .clk(clk),
    .j(block25_q[0]),
    .k(block23_out[0]),
    .Q(block26_Q)
  );

  ref_block27 u27 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block27_predict_valid),
    .predict_taken(block27_predict_taken),
    .train_mispredicted(block26_Q),
    .train_taken(block27_train_taken),
    .train_history({block27_train_history_hi, block9_out}),
    .predict_history(block27_predict_history)
  );

  ref_block28 u28 (
    .clk(clk),
    .reset(reset),
    .d(block27_predict_history[7:0]),
    .q(block28_q)
  );

  ref_block29 u29 (
    .clk(clk),
    .areset(reset),
    .bump_left(block28_q[0]),
    .bump_right(block20_out_and),
    .ground(block18_out_different[0]),
    .dig(block7_z),
    .walk_left(block29_walk_left),
    .walk_right(block29_walk_right),
    .aaah(block29_aaah),
    .digging(block29_digging)
  );

  ref_block30 u30 (
    .in({block30_in_hi, block29_digging}),
    .out(block30_out)
  );

  ref_block31 u31 (
    .clk(clk),
    .areset(reset),
    .d(block30_out[7:0]),
    .q(block31_q)
  );

  ref_block32 u32 (
    .clk(clk),
    .areset(reset),
    .in(block29_walk_right),
    .out(block32_out)
  );

  ref_block33 u33 (
    .in1(block33_in1),
    .in2(block33_in2),
    .in3(block32_out),
    .out(block33_out)
  );

  ref_block34 u34 (
    .in({block34_in_hi, block29_aaah}),
    .pos(block34_pos)
  );

  ref_block35 u35 (
    .clk(clk),
    .areset(reset),
    .bump_left(block35_bump_left),
    .bump_right(block33_out),
    .ground(block34_pos[0]),
    .dig(block29_walk_left),
    .walk_left(block35_walk_left),
    .walk_right(block35_walk_right),
    .aaah(block35_aaah),
    .digging(block35_digging)
  );

  ref_block36 u36 (
    .a({block36_a_hi, block35_walk_right}),
    .b({block36_b_hi, block35_digging}),
    .s(block36_s),
    .overflow(block36_overflow)
  );

endmodule
