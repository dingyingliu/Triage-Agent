
module ref_block1 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block2 (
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
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block5 (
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



module ref_block6 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule



module ref_block7 (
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



module ref_block8 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block9 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block10 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block11 (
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



module ref_block12 (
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



module ref_block13 (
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



module ref_block14 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block15 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block16 (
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



module ref_block17 (
  input mode,
  input too_cold,
  input too_hot,
  input fan_on,
  output heater,
  output aircon,
  output fan
);

  assign fan = (mode ? too_cold : too_hot) | fan_on;
  assign heater = (mode & too_cold);
  assign aircon = (~mode & too_hot);

endmodule



module ref_block18 (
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



module ref_block19 (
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



module ref_block20 (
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



module ref_block21 (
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



module ref_block22 (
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



module ref_block23 (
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



module ref_block24 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block25 (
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



module ref_block26 (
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



module ref_block27 (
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



module ref_block28 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block29 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block30 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block31 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block32 (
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



module ref_block33 (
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



module ref_block34 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block35 (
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



module ref_block36 (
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


module RefModule (
  input clk,
  input reset,
  input block1_in1,
  input block1_in2,
  input block1_in3,
  input [6:0] block2_code_hi,
  input block3_b,
  input [1022:0] block4_in_hi,
  input [6:0] block4_sel_hi,
  input [1:0] block6_A,
  input block6_B_hi,
  input block7_load,
  input [510:0] block7_data_hi,
  input [98:0] block8_in_hi,
  input block9_a,
  input block9_b,
  input block10_d,
  input block12_bump_left,
  input block12_ground,
  input [15:0] block13_a,
  input [14:0] block13_b_hi,
  input [15:0] block13_c,
  input [14:0] block13_d_hi,
  input [15:0] block13_e,
  input [15:0] block13_f,
  input [14:0] block13_g_hi,
  input [14:0] block13_h_hi,
  input [15:0] block13_i,
  input [3:0] block13_sel,
  input [6:0] block14_in_hi,
  input [98:0] block15_in_hi,
  input [6:0] block16_a_hi,
  input [6:0] block16_b_hi,
  input [7:0] block16_c,
  input [7:0] block16_d,
  input block17_too_hot,
  input block18_x1,
  input block19_train_taken,
  input [30:0] block19_train_history_hi,
  input [2:0] block20_a,
  input block21_a,
  input block22_b,
  input block22_d,
  input [2:0] block23_x_hi,
  input [1:0] block24_in_hi,
  input [1:0] block25_a_hi,
  input block28_j,
  input [6:0] block29_in_hi,
  input block30_a,
  input [2:0] block32_in_hi,
  input [5:0] block33_d_hi,
  input [91:0] block34_in_hi,
  input block35_p1e,
  input block35_p2c,
  output block35_p1y,
  output block35_p2y,
  output [3:0] block36_q
);

  wire block1_out;
  wire [3:0] block2_out;
  wire block2_valid;
  wire block3_out_and;
  wire block3_out_or;
  wire block3_out_xor;
  wire block3_out_nand;
  wire block3_out_nor;
  wire block3_out_xnor;
  wire block3_out_anotb;
  wire [3:0] block4_out;
  wire block5_out;
  wire block6_z;
  wire [511:0] block7_q;
  wire block8_out_xor;
  wire block9_cout;
  wire block9_sum;
  wire block10_out;
  wire block11_out_assign;
  wire block11_out_always_comb;
  wire block11_out_always_ff;
  wire block12_walk_left;
  wire block12_walk_right;
  wire block12_aaah;
  wire block12_digging;
  wire [15:0] block13_out;
  wire [31:0] block14_out;
  wire [99:0] block15_out;
  wire [7:0] block16_min;
  wire block17_heater;
  wire block17_aircon;
  wire block17_fan;
  wire block18_f;
  wire [31:0] block19_predict_history;
  wire [2:0] block20_out_or_bitwise;
  wire block20_out_or_logical;
  wire [5:0] block20_out_not;
  wire block21_q;
  wire block21_state;
  wire block22_out;
  wire block22_out_n;
  wire block23_f;
  wire [1:0] block24_out;
  wire [15:0] block25_q;
  wire block26_out;
  wire block27_done;
  wire block28_Q;
  wire [7:0] block29_out;
  wire block30_q;
  wire block31_out;
  wire [1:0] block32_pos;
  wire [7:0] block33_q;
  wire [99:0] block34_out_both;
  wire [99:0] block34_out_any;
  wire [99:0] block34_out_different;

  ref_block1 u1 (
    .in1(block1_in1),
    .in2(block1_in2),
    .in3(block1_in3),
    .out(block1_out)
  );

  ref_block2 u2 (
    .code({block2_code_hi, block1_out}),
    .out(block2_out),
    .valid(block2_valid)
  );

  ref_block3 u3 (
    .a(block2_out[0]),
    .b(block3_b),
    .out_and(block3_out_and),
    .out_or(block3_out_or),
    .out_xor(block3_out_xor),
    .out_nand(block3_out_nand),
    .out_nor(block3_out_nor),
    .out_xnor(block3_out_xnor),
    .out_anotb(block3_out_anotb)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out_and}),
    .sel({block4_sel_hi, block3_out_anotb}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .in(block3_out_or),
    .out(block5_out)
  );

  ref_block6 u6 (
    .A(block6_A),
    .B({block6_B_hi, block3_out_xor}),
    .z(block6_z)
  );

  ref_block7 u7 (
    .clk(clk),
    .load(block7_load),
    .data({block7_data_hi, block6_z}),
    .q(block7_q)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block3_out_nand}),
    .out_and(),
    .out_or(),
    .out_xor(block8_out_xor)
  );

  ref_block9 u9 (
    .a(block9_a),
    .b(block9_b),
    .cin(block3_out_nor),
    .cout(block9_cout),
    .sum(block9_sum)
  );

  ref_block10 u10 (
    .a(block3_out_xnor),
    .b(block7_q[0]),
    .c(block5_out),
    .d(block10_d),
    .out(block10_out)
  );

  ref_block11 u11 (
    .clk(clk),
    .a(block4_out[0]),
    .b(block8_out_xor),
    .out_assign(block11_out_assign),
    .out_always_comb(block11_out_always_comb),
    .out_always_ff(block11_out_always_ff)
  );

  ref_block12 u12 (
    .clk(clk),
    .areset(reset),
    .bump_left(block12_bump_left),
    .bump_right(block9_cout),
    .ground(block12_ground),
    .dig(block9_sum),
    .walk_left(block12_walk_left),
    .walk_right(block12_walk_right),
    .aaah(block12_aaah),
    .digging(block12_digging)
  );

  ref_block13 u13 (
    .a(block13_a),
    .b({block13_b_hi, block12_walk_right}),
    .c(block13_c),
    .d({block13_d_hi, block2_valid}),
    .e(block13_e),
    .f(block13_f),
    .g({block13_g_hi, block12_digging}),
    .h({block13_h_hi, block11_out_always_ff}),
    .i(block13_i),
    .sel(block13_sel),
    .out(block13_out)
  );

  ref_block14 u14 (
    .in({block14_in_hi, block12_walk_left}),
    .out(block14_out)
  );

  ref_block15 u15 (
    .in({block15_in_hi, block11_out_always_comb}),
    .out(block15_out)
  );

  ref_block16 u16 (
    .a({block16_a_hi, block12_aaah}),
    .b({block16_b_hi, block11_out_assign}),
    .c(block16_c),
    .d(block16_d),
    .min(block16_min)
  );

  ref_block17 u17 (
    .mode(block10_out),
    .too_cold(block16_min[0]),
    .too_hot(block17_too_hot),
    .fan_on(block13_out[0]),
    .heater(block17_heater),
    .aircon(block17_aircon),
    .fan(block17_fan)
  );

  ref_block18 u18 (
    .x3(block17_fan),
    .x2(block15_out[0]),
    .x1(block18_x1),
    .f(block18_f)
  );

  ref_block19 u19 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block18_f),
    .predict_taken(block14_out[0]),
    .train_mispredicted(block17_heater),
    .train_taken(block19_train_taken),
    .train_history({block19_train_history_hi, block17_aircon}),
    .predict_history(block19_predict_history)
  );

  ref_block20 u20 (
    .a(block20_a),
    .b(block19_predict_history[2:0]),
    .out_or_bitwise(block20_out_or_bitwise),
    .out_or_logical(block20_out_or_logical),
    .out_not(block20_out_not)
  );

  ref_block21 u21 (
    .clk(clk),
    .a(block21_a),
    .b(block20_out_not[0]),
    .q(block21_q),
    .state(block21_state)
  );

  ref_block22 u22 (
    .a(block21_q),
    .b(block22_b),
    .c(block20_out_or_logical),
    .d(block22_d),
    .out(block22_out),
    .out_n(block22_out_n)
  );

  ref_block23 u23 (
    .x({block23_x_hi, block22_out}),
    .f(block23_f)
  );

  ref_block24 u24 (
    .in({block24_in_hi, block22_out_n}),
    .out(block24_out)
  );

  ref_block25 u25 (
    .a({block25_a_hi, block23_f}),
    .q(block25_q)
  );

  ref_block26 u26 (
    .clk(clk),
    .areset(reset),
    .in(block24_out[0]),
    .out(block26_out)
  );

  ref_block27 u27 (
    .clk(clk),
    .reset(reset),
    .in(block25_q[7:0]),
    .done(block27_done)
  );

  ref_block28 u28 (
    .clk(clk),
    .j(block28_j),
    .k(block27_done),
    .Q(block28_Q)
  );

  ref_block29 u29 (
    .in({block29_in_hi, block28_Q}),
    .out(block29_out)
  );

  ref_block30 u30 (
    .a(block30_a),
    .b(block29_out[0]),
    .c(block21_state),
    .d(block26_out),
    .q(block30_q)
  );

  ref_block31 u31 (
    .a(block20_out_or_bitwise[0]),
    .b(block30_q),
    .c(block3_out_or),
    .out(block31_out)
  );

  ref_block32 u32 (
    .in({block32_in_hi, block31_out}),
    .pos(block32_pos)
  );

  ref_block33 u33 (
    .clk(clk),
    .reset(reset),
    .d({block33_d_hi, block32_pos}),
    .q(block33_q)
  );

  ref_block34 u34 (
    .in({block34_in_hi, block33_q}),
    .out_both(block34_out_both),
    .out_any(block34_out_any),
    .out_different(block34_out_different)
  );

  ref_block35 u35 (
    .p1a(block34_out_both[0]),
    .p1b(block34_out_different[0]),
    .p1c(block34_out_any[0]),
    .p1d(block3_out_xnor),
    .p1e(block35_p1e),
    .p1f(block22_out_n),
    .p2a(block3_out_anotb),
    .p2b(block34_out_both[0]),
    .p2c(block35_p2c),
    .p2d(block6_z),
    .p1y(block35_p1y),
    .p2y(block35_p2y)
  );

  ref_block36 u36 (
    .clk(clk),
    .reset(reset),
    .q(block36_q)
  );

endmodule
