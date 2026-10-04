
module ref_block1 (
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



module ref_block2 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block3 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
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



module ref_block7 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block8 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block9 (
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



module ref_block10 (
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



module ref_block11 (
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



module ref_block12 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block13 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block14 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block15 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block16 (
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



module ref_block17 (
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



module ref_block18 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block19 (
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



module ref_block20 (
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



module ref_block21 (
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



module ref_block22 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block23 (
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



module ref_block24 (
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



module ref_block25 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block26 (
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



module ref_block27 (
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



module ref_block28 (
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



module ref_block29 (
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



module ref_block30 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block31 (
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



module ref_block32 (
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



module ref_block33 (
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



module ref_block34 (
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



module ref_block35 (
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



module ref_block36 (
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



module ref_block37 (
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



module ref_block38 (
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



module ref_block39 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block40 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block41 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block42 (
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



module ref_block43 (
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



module ref_block44 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block45 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block46 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block47 (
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



module ref_block48 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_mode,
  input block1_too_cold,
  input block1_too_hot,
  input block1_fan_on,
  input [30:0] block2_in_hi,
  input [6:0] block5_in_hi,
  input [6:0] block6_d_hi,
  input block11_train_mispredicted,
  input [67:0] block12_in_hi,
  input [98:0] block13_in_hi,
  input block15_in2,
  input block16_state_hi,
  input [509:0] block17_data_hi,
  input [6:0] block18_b_hi,
  input block19_b,
  input block20_ground,
  input block20_dig,
  input block21_b,
  input [98:0] block22_in_hi,
  input [1:0] block23_sel_hi,
  input [2:0] block23_data0_hi,
  input [3:0] block23_data1,
  input [2:0] block23_data2_hi,
  input [3:0] block23_data3,
  input [2:0] block23_data4_hi,
  input [3:0] block23_data5,
  input block24_bump_left,
  input block24_bump_right,
  input block24_ground,
  input block26_bump_left,
  input [1:0] block28_a_hi,
  input [14:0] block29_a_hi,
  input [15:0] block29_b,
  input [15:0] block29_c,
  input [15:0] block29_d,
  input [14:0] block29_e_hi,
  input [14:0] block29_f_hi,
  input [14:0] block29_g_hi,
  input [14:0] block29_h_hi,
  input [2:0] block29_sel_hi,
  input [1022:0] block30_in_hi,
  input [7:0] block30_sel,
  input block31_a,
  input block31_b,
  input block31_c,
  input block32_load,
  input [510:0] block32_data_hi,
  input [6:0] block33_d_hi,
  input block34_a,
  input [6:0] block36_a_hi,
  input [6:0] block36_b_hi,
  input [5:0] block36_c_hi,
  input [6:0] block36_d_hi,
  input block37_p2a,
  input block37_p2c,
  input block38_bump_left,
  input block38_ground,
  input [253:0] block39_in_hi,
  input [2:0] block40_in_hi,
  input block41_a,
  input block41_d,
  input [6:0] block42_d_hi,
  input block45_b,
  input block45_e,
  input [6:0] block46_in_hi,
  input block48_b,
  input block48_c,
  output [24:0] block45_out,
  output block48_q
);

  wire block1_heater;
  wire block1_aircon;
  wire block1_fan;
  wire [31:0] block2_out;
  wire [31:0] block3_out;
  wire block4_f;
  wire block5_done;
  wire [7:0] block6_q;
  wire block7_out;
  wire block8_cout;
  wire block8_sum;
  wire block9_out;
  wire block10_out;
  wire [31:0] block11_predict_history;
  wire block12_out_xor;
  wire [99:0] block13_out_both;
  wire [99:0] block13_out_any;
  wire [99:0] block13_out_different;
  wire [1:0] block14_out;
  wire block15_out;
  wire [1:0] block16_next_state;
  wire block16_out;
  wire [511:0] block17_q;
  wire [7:0] block18_s;
  wire block18_overflow;
  wire block19_q;
  wire block19_state;
  wire block20_walk_left;
  wire block20_walk_right;
  wire block20_aaah;
  wire block20_digging;
  wire block21_out_and;
  wire block21_out_or;
  wire block21_out_xor;
  wire block21_out_nand;
  wire block21_out_nor;
  wire block21_out_xnor;
  wire block21_out_anotb;
  wire [99:0] block22_out;
  wire [3:0] block23_out;
  wire block24_walk_left;
  wire block24_walk_right;
  wire block24_aaah;
  wire block24_digging;
  wire block25_q;
  wire block26_walk_left;
  wire block26_walk_right;
  wire block27_out_assign;
  wire block27_out_always_comb;
  wire block27_out_always_ff;
  wire [15:0] block28_q;
  wire [15:0] block29_out;
  wire [3:0] block30_out;
  wire block31_out;
  wire [511:0] block32_q;
  wire [7:0] block33_q;
  wire block34_out;
  wire block34_out_n;
  wire [1:0] block35_pos;
  wire [7:0] block36_min;
  wire block37_p1y;
  wire block37_p2y;
  wire block38_walk_left;
  wire block38_walk_right;
  wire block38_aaah;
  wire [7:0] block39_out;
  wire block40_out_and;
  wire block40_out_or;
  wire block40_out_xor;
  wire block41_out;
  wire [7:0] block42_q;
  wire block43_z;
  wire block44_Q;
  wire [7:0] block46_out;
  wire [3:0] block47_q;

  ref_block1 u1 (
    .mode(block1_mode),
    .too_cold(block1_too_cold),
    .too_hot(block1_too_hot),
    .fan_on(block1_fan_on),
    .heater(block1_heater),
    .aircon(block1_aircon),
    .fan(block1_fan)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_heater}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .in(block2_out[7:0]),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x3(block1_fan),
    .x2(block1_aircon),
    .x1(block3_out[0]),
    .f(block4_f)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .in({block5_in_hi, block4_f}),
    .done(block5_done)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .d({block6_d_hi, block5_done}),
    .q(block6_q)
  );

  ref_block7 u7 (
    .a(block6_q[0]),
    .b(block1_aircon),
    .c(block2_out[0]),
    .out(block7_out)
  );

  ref_block8 u8 (
    .a(block7_out),
    .b(block5_done),
    .cin(block1_fan),
    .cout(block8_cout),
    .sum(block8_sum)
  );

  ref_block9 u9 (
    .clk(clk),
    .areset(reset),
    .in(block8_sum),
    .out(block9_out)
  );

  ref_block10 u10 (
    .clk(clk),
    .reset(reset),
    .in(block8_cout),
    .out(block10_out)
  );

  ref_block11 u11 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block10_out),
    .predict_taken(block9_out),
    .train_mispredicted(block11_train_mispredicted),
    .train_taken(block1_aircon),
    .train_history(block3_out),
    .predict_history(block11_predict_history)
  );

  ref_block12 u12 (
    .in({block12_in_hi, block11_predict_history}),
    .out_and(),
    .out_or(),
    .out_xor(block12_out_xor)
  );

  ref_block13 u13 (
    .in({block13_in_hi, block12_out_xor}),
    .out_both(block13_out_both),
    .out_any(block13_out_any),
    .out_different(block13_out_different)
  );

  ref_block14 u14 (
    .in(block13_out_both[2:0]),
    .out(block14_out)
  );

  ref_block15 u15 (
    .in1(block14_out[0]),
    .in2(block15_in2),
    .in3(block13_out_different[0]),
    .out(block15_out)
  );

  ref_block16 u16 (
    .in(block13_out_any[0]),
    .state({block16_state_hi, block15_out}),
    .next_state(block16_next_state),
    .out(block16_out)
  );

  ref_block17 u17 (
    .clk(clk),
    .load(block16_out),
    .data({block17_data_hi, block16_next_state}),
    .q(block17_q)
  );

  ref_block18 u18 (
    .a(block17_q[7:0]),
    .b({block18_b_hi, block5_done}),
    .s(block18_s),
    .overflow(block18_overflow)
  );

  ref_block19 u19 (
    .clk(clk),
    .a(block18_s[0]),
    .b(block19_b),
    .q(block19_q),
    .state(block19_state)
  );

  ref_block20 u20 (
    .clk(clk),
    .areset(reset),
    .bump_left(block18_overflow),
    .bump_right(block19_q),
    .ground(block20_ground),
    .dig(block20_dig),
    .walk_left(block20_walk_left),
    .walk_right(block20_walk_right),
    .aaah(block20_aaah),
    .digging(block20_digging)
  );

  ref_block21 u21 (
    .a(block20_aaah),
    .b(block21_b),
    .out_and(block21_out_and),
    .out_or(block21_out_or),
    .out_xor(block21_out_xor),
    .out_nand(block21_out_nand),
    .out_nor(block21_out_nor),
    .out_xnor(block21_out_xnor),
    .out_anotb(block21_out_anotb)
  );

  ref_block22 u22 (
    .in({block22_in_hi, block21_out_and}),
    .out(block22_out)
  );

  ref_block23 u23 (
    .sel({block23_sel_hi, block20_digging}),
    .data0({block23_data0_hi, block20_walk_right}),
    .data1(block23_data1),
    .data2({block23_data2_hi, block21_out_xor}),
    .data3(block23_data3),
    .data4({block23_data4_hi, block21_out_or}),
    .data5(block23_data5),
    .out(block23_out)
  );

  ref_block24 u24 (
    .clk(clk),
    .areset(reset),
    .bump_left(block24_bump_left),
    .bump_right(block24_bump_right),
    .ground(block24_ground),
    .dig(block21_out_anotb),
    .walk_left(block24_walk_left),
    .walk_right(block24_walk_right),
    .aaah(block24_aaah),
    .digging(block24_digging)
  );

  ref_block25 u25 (
    .a(block21_out_xnor),
    .b(block21_out_nand),
    .c(block23_out[0]),
    .d(block22_out[0]),
    .q(block25_q)
  );

  ref_block26 u26 (
    .clk(clk),
    .areset(reset),
    .bump_left(block26_bump_left),
    .bump_right(block21_out_nor),
    .walk_left(block26_walk_left),
    .walk_right(block26_walk_right)
  );

  ref_block27 u27 (
    .clk(clk),
    .a(block26_walk_left),
    .b(block24_digging),
    .out_assign(block27_out_assign),
    .out_always_comb(block27_out_always_comb),
    .out_always_ff(block27_out_always_ff)
  );

  ref_block28 u28 (
    .a({block28_a_hi, block27_out_always_ff}),
    .q(block28_q)
  );

  ref_block29 u29 (
    .a({block29_a_hi, block24_walk_left}),
    .b(block29_b),
    .c(block29_c),
    .d(block29_d),
    .e({block29_e_hi, block27_out_always_comb}),
    .f({block29_f_hi, block27_out_assign}),
    .g({block29_g_hi, block24_walk_right}),
    .h({block29_h_hi, block24_aaah}),
    .i(block28_q),
    .sel({block29_sel_hi, block25_q}),
    .out(block29_out)
  );

  ref_block30 u30 (
    .in({block30_in_hi, block20_walk_left}),
    .sel(block30_sel),
    .out(block30_out)
  );

  ref_block31 u31 (
    .a(block31_a),
    .b(block31_b),
    .c(block31_c),
    .d(block26_walk_right),
    .out(block31_out)
  );

  ref_block32 u32 (
    .clk(clk),
    .load(block32_load),
    .data({block32_data_hi, block31_out}),
    .q(block32_q)
  );

  ref_block33 u33 (
    .clk(clk),
    .areset(reset),
    .d({block33_d_hi, block19_state}),
    .q(block33_q)
  );

  ref_block34 u34 (
    .a(block34_a),
    .b(block30_out[0]),
    .c(block32_q[0]),
    .d(block29_out[0]),
    .out(block34_out),
    .out_n(block34_out_n)
  );

  ref_block35 u35 (
    .in(block33_q[3:0]),
    .pos(block35_pos)
  );

  ref_block36 u36 (
    .a({block36_a_hi, block34_out}),
    .b({block36_b_hi, block34_out_n}),
    .c({block36_c_hi, block35_pos}),
    .d({block36_d_hi, block25_q}),
    .min(block36_min)
  );

  ref_block37 u37 (
    .p1a(block36_min[0]),
    .p1b(block30_out[0]),
    .p1c(block1_fan),
    .p1d(block24_walk_right),
    .p1e(block4_f),
    .p1f(block21_out_or),
    .p2a(block37_p2a),
    .p2b(block36_min[0]),
    .p2c(block37_p2c),
    .p2d(block20_digging),
    .p1y(block37_p1y),
    .p2y(block37_p2y)
  );

  ref_block38 u38 (
    .clk(clk),
    .areset(reset),
    .bump_left(block38_bump_left),
    .bump_right(block37_p1y),
    .ground(block38_ground),
    .walk_left(block38_walk_left),
    .walk_right(block38_walk_right),
    .aaah(block38_aaah)
  );

  ref_block39 u39 (
    .in({block39_in_hi, block38_walk_right}),
    .out(block39_out)
  );

  ref_block40 u40 (
    .in({block40_in_hi, block37_p2y}),
    .out_and(block40_out_and),
    .out_or(block40_out_or),
    .out_xor(block40_out_xor)
  );

  ref_block41 u41 (
    .a(block41_a),
    .b(block40_out_xor),
    .c(block40_out_and),
    .d(block41_d),
    .out(block41_out)
  );

  ref_block42 u42 (
    .clk(clk),
    .reset(reset),
    .d({block42_d_hi, block40_out_or}),
    .q(block42_q)
  );

  ref_block43 u43 (
    .clk(clk),
    .x(block38_aaah),
    .z(block43_z)
  );

  ref_block44 u44 (
    .clk(clk),
    .j(block41_out),
    .k(block39_out[0]),
    .Q(block44_Q)
  );

  ref_block45 u45 (
    .a(block38_walk_left),
    .b(block45_b),
    .c(block42_q[0]),
    .d(block43_z),
    .e(block45_e),
    .out(block45_out)
  );

  ref_block46 u46 (
    .in({block46_in_hi, block44_Q}),
    .out(block46_out)
  );

  ref_block47 u47 (
    .clk(clk),
    .reset(reset),
    .q(block47_q)
  );

  ref_block48 u48 (
    .a(block47_q[0]),
    .b(block48_b),
    .c(block48_c),
    .d(block46_out[0]),
    .q(block48_q)
  );

endmodule
