
module ref_block1 (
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



module ref_block2 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block3 (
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



module ref_block4 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block5 (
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



module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule



module ref_block7 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block8 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block9 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block10 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block11 (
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



module ref_block12 (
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



module ref_block13 (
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



module ref_block14 (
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



module ref_block15 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block16 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block17 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block18 (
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



module ref_block19 (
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



module ref_block20 (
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



module ref_block21 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block22 (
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



module ref_block23 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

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



module ref_block25 (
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



module ref_block26 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block27 (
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



module ref_block28 (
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



module ref_block29 (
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



module ref_block30 (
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



module ref_block31 (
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
      q <=
      ~((q[$bits(q)-1:1] & q[$bits(q)-1:0] & {q[$bits(q)-2:0], 1'b0}) |
      (~q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) |
      (q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) )
      ;
    end
  end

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



module ref_block34 (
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



module ref_block35 (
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



module ref_block36 (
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



module ref_block37 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block38 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block39 (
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



module ref_block40 (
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



module ref_block41 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule



module ref_block42 (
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



module ref_block43 (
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



module ref_block44 (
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



module ref_block45 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block46 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block47 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block48 (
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


module RefModule (
  input clk,
  input reset,
  input block1_bump_left,
  input block1_bump_right,
  input block1_ground,
  input [6:0] block2_in_hi,
  input [1:0] block3_b_hi,
  input block4_a,
  input [1:0] block5_d_hi,
  input block6_c,
  input [6:0] block8_in_hi,
  input block9_b,
  input [74:0] block10_in_hi,
  input block14_predict_valid,
  input block14_predict_taken,
  input block14_train_mispredicted,
  input [31:0] block14_train_history,
  input block15_j,
  input [1:0] block17_in_hi,
  input [5:0] block18_a_hi,
  input [7:0] block18_b,
  input [6:0] block18_c_hi,
  input [3:0] block18_d_hi,
  input block20_x2,
  input [98:0] block21_in_hi,
  input block22_in,
  input block22_state_hi,
  input block23_B_hi,
  input block24_bump_left,
  input block25_b,
  input [253:0] block26_in_hi,
  input [510:0] block28_data_hi,
  input block29_a,
  input block30_bump_left,
  input block31_mode,
  input [510:0] block32_data_hi,
  input block33_bump_left,
  input block33_ground,
  input block37_b,
  input block37_c,
  input block38_a,
  input block39_p1b,
  input block39_p1e,
  input block39_p2a,
  input block39_p2c,
  input block39_p2d,
  input [6:0] block40_d_hi,
  input block41_b,
  input [6:0] block42_in_hi,
  input block43_in_hi,
  input block44_a,
  input [1022:0] block45_in_hi,
  input [7:0] block45_sel,
  input [30:0] block46_in_hi,
  input [98:0] block47_in_hi,
  output [1:0] block43_pos,
  output block44_out_nand,
  output block44_out_anotb,
  output [3:0] block45_out,
  output [99:0] block47_out,
  output block48_out,
  output block48_out_n
);

  wire block1_walk_left;
  wire block1_walk_right;
  wire block1_aaah;
  wire [31:0] block2_out;
  wire [2:0] block3_out_or_bitwise;
  wire block3_out_or_logical;
  wire [5:0] block3_out_not;
  wire block4_out;
  wire [7:0] block5_q;
  wire block6_q;
  wire block7_out;
  wire [7:0] block8_out;
  wire [24:0] block9_out;
  wire [99:0] block10_out_both;
  wire [99:0] block10_out_any;
  wire [99:0] block10_out_different;
  wire block11_done;
  wire [3:0] block12_q;
  wire block13_f;
  wire [31:0] block14_predict_history;
  wire block15_Q;
  wire block16_z;
  wire [1:0] block17_out;
  wire [7:0] block18_min;
  wire [3:0] block19_out;
  wire block19_valid;
  wire block20_f;
  wire block21_out_xor;
  wire [1:0] block22_next_state;
  wire block22_out;
  wire block23_z;
  wire block24_walk_left;
  wire block24_walk_right;
  wire block24_aaah;
  wire block24_digging;
  wire block25_out;
  wire [7:0] block26_out;
  wire block27_out;
  wire [511:0] block28_q;
  wire block29_out_assign;
  wire block29_out_always_comb;
  wire block29_out_always_ff;
  wire block30_walk_left;
  wire block30_walk_right;
  wire block31_heater;
  wire block31_aircon;
  wire block31_fan;
  wire [511:0] block32_q;
  wire block33_walk_left;
  wire block33_walk_right;
  wire block33_aaah;
  wire block33_digging;
  wire [15:0] block34_q;
  wire block35_z;
  wire [7:0] block36_q;
  wire block37_out;
  wire block38_q;
  wire block39_p1y;
  wire block39_p2y;
  wire [7:0] block40_q;
  wire block41_out_assign;
  wire block41_out_alwaysblock;
  wire [2:0] block42_pos;
  wire block44_out_and;
  wire block44_out_or;
  wire block44_out_xor;
  wire block44_out_nor;
  wire block44_out_xnor;
  wire [31:0] block46_out;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_bump_left),
    .bump_right(block1_bump_right),
    .ground(block1_ground),
    .walk_left(block1_walk_left),
    .walk_right(block1_walk_right),
    .aaah(block1_aaah)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_walk_right}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block2_out[2:0]),
    .b({block3_b_hi, block1_aaah}),
    .out_or_bitwise(block3_out_or_bitwise),
    .out_or_logical(block3_out_or_logical),
    .out_not(block3_out_not)
  );

  ref_block4 u4 (
    .a(block4_a),
    .b(block3_out_or_logical),
    .c(block3_out_or_bitwise[0]),
    .out(block4_out)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .d({block5_d_hi, block3_out_not}),
    .q(block5_q)
  );

  ref_block6 u6 (
    .a(block1_walk_left),
    .b(block4_out),
    .c(block6_c),
    .d(block5_q[0]),
    .q(block6_q)
  );

  ref_block7 u7 (
    .in1(block6_q),
    .in2(block3_out_or_bitwise[0]),
    .in3(block3_out_or_bitwise[0]),
    .out(block7_out)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_out}),
    .out(block8_out)
  );

  ref_block9 u9 (
    .a(block8_out[0]),
    .b(block9_b),
    .c(block3_out_or_bitwise[0]),
    .d(block8_out[0]),
    .e(block3_out_or_logical),
    .out(block9_out)
  );

  ref_block10 u10 (
    .in({block10_in_hi, block9_out}),
    .out_both(block10_out_both),
    .out_any(block10_out_any),
    .out_different(block10_out_different)
  );

  ref_block11 u11 (
    .clk(clk),
    .reset(reset),
    .in(block10_out_both[7:0]),
    .done(block11_done)
  );

  ref_block12 u12 (
    .clk(clk),
    .reset(reset),
    .q(block12_q)
  );

  ref_block13 u13 (
    .x(block10_out_different[3:0]),
    .f(block13_f)
  );

  ref_block14 u14 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block14_predict_valid),
    .predict_taken(block14_predict_taken),
    .train_mispredicted(block14_train_mispredicted),
    .train_taken(block10_out_any[0]),
    .train_history(block14_train_history),
    .predict_history(block14_predict_history)
  );

  ref_block15 u15 (
    .clk(clk),
    .j(block15_j),
    .k(block13_f),
    .Q(block15_Q)
  );

  ref_block16 u16 (
    .x(block15_Q),
    .y(block14_predict_history[0]),
    .z(block16_z)
  );

  ref_block17 u17 (
    .in({block17_in_hi, block11_done}),
    .out(block17_out)
  );

  ref_block18 u18 (
    .a({block18_a_hi, block17_out}),
    .b(block18_b),
    .c({block18_c_hi, block16_z}),
    .d({block18_d_hi, block12_q}),
    .min(block18_min)
  );

  ref_block19 u19 (
    .code(block18_min),
    .out(block19_out),
    .valid(block19_valid)
  );

  ref_block20 u20 (
    .x3(block19_valid),
    .x2(block20_x2),
    .x1(block19_out[0]),
    .f(block20_f)
  );

  ref_block21 u21 (
    .in({block21_in_hi, block20_f}),
    .out_and(),
    .out_or(),
    .out_xor(block21_out_xor)
  );

  ref_block22 u22 (
    .in(block22_in),
    .state({block22_state_hi, block21_out_xor}),
    .next_state(block22_next_state),
    .out(block22_out)
  );

  ref_block23 u23 (
    .A(block22_next_state),
    .B({block23_B_hi, block22_out}),
    .z(block23_z)
  );

  ref_block24 u24 (
    .clk(clk),
    .areset(reset),
    .bump_left(block24_bump_left),
    .bump_right(block23_z),
    .ground(block6_q),
    .dig(block15_Q),
    .walk_left(block24_walk_left),
    .walk_right(block24_walk_right),
    .aaah(block24_aaah),
    .digging(block24_digging)
  );

  ref_block25 u25 (
    .a(block24_digging),
    .b(block25_b),
    .c(block24_walk_left),
    .d(block24_walk_right),
    .out(block25_out)
  );

  ref_block26 u26 (
    .in({block26_in_hi, block25_out}),
    .out(block26_out)
  );

  ref_block27 u27 (
    .clk(clk),
    .reset(reset),
    .in(block26_out[0]),
    .out(block27_out)
  );

  ref_block28 u28 (
    .clk(clk),
    .load(block27_out),
    .data({block28_data_hi, block24_aaah}),
    .q(block28_q)
  );

  ref_block29 u29 (
    .clk(clk),
    .a(block29_a),
    .b(block28_q[0]),
    .out_assign(block29_out_assign),
    .out_always_comb(block29_out_always_comb),
    .out_always_ff(block29_out_always_ff)
  );

  ref_block30 u30 (
    .clk(clk),
    .areset(reset),
    .bump_left(block30_bump_left),
    .bump_right(block29_out_always_ff),
    .walk_left(block30_walk_left),
    .walk_right(block30_walk_right)
  );

  ref_block31 u31 (
    .mode(block31_mode),
    .too_cold(block29_out_assign),
    .too_hot(block30_walk_right),
    .fan_on(block29_out_always_comb),
    .heater(block31_heater),
    .aircon(block31_aircon),
    .fan(block31_fan)
  );

  ref_block32 u32 (
    .clk(clk),
    .load(block31_heater),
    .data({block32_data_hi, block31_aircon}),
    .q(block32_q)
  );

  ref_block33 u33 (
    .clk(clk),
    .areset(reset),
    .bump_left(block33_bump_left),
    .bump_right(block30_walk_left),
    .ground(block33_ground),
    .dig(block31_fan),
    .walk_left(block33_walk_left),
    .walk_right(block33_walk_right),
    .aaah(block33_aaah),
    .digging(block33_digging)
  );

  ref_block34 u34 (
    .a(block32_q[2:0]),
    .q(block34_q)
  );

  ref_block35 u35 (
    .clk(clk),
    .x(block33_walk_left),
    .z(block35_z)
  );

  ref_block36 u36 (
    .clk(clk),
    .reset(reset),
    .d(block34_q[7:0]),
    .q(block36_q)
  );

  ref_block37 u37 (
    .a(block35_z),
    .b(block37_b),
    .c(block37_c),
    .d(block36_q[0]),
    .out(block37_out)
  );

  ref_block38 u38 (
    .a(block38_a),
    .b(block33_aaah),
    .c(block37_out),
    .d(block33_walk_right),
    .q(block38_q)
  );

  ref_block39 u39 (
    .p1a(block33_digging),
    .p1b(block39_p1b),
    .p1c(block38_q),
    .p1d(block33_walk_right),
    .p1e(block39_p1e),
    .p1f(block3_out_or_logical),
    .p2a(block39_p2a),
    .p2b(block3_out_or_logical),
    .p2c(block39_p2c),
    .p2d(block39_p2d),
    .p1y(block39_p1y),
    .p2y(block39_p2y)
  );

  ref_block40 u40 (
    .clk(clk),
    .areset(reset),
    .d({block40_d_hi, block39_p2y}),
    .q(block40_q)
  );

  ref_block41 u41 (
    .a(block40_q[0]),
    .b(block41_b),
    .out_assign(block41_out_assign),
    .out_alwaysblock(block41_out_alwaysblock)
  );

  ref_block42 u42 (
    .in({block42_in_hi, block39_p1y}),
    .pos(block42_pos)
  );

  ref_block43 u43 (
    .in({block43_in_hi, block42_pos}),
    .pos(block43_pos)
  );

  ref_block44 u44 (
    .a(block44_a),
    .b(block41_out_assign),
    .out_and(block44_out_and),
    .out_or(block44_out_or),
    .out_xor(block44_out_xor),
    .out_nand(block44_out_nand),
    .out_nor(block44_out_nor),
    .out_xnor(block44_out_xnor),
    .out_anotb(block44_out_anotb)
  );

  ref_block45 u45 (
    .in({block45_in_hi, block41_out_alwaysblock}),
    .sel(block45_sel),
    .out(block45_out)
  );

  ref_block46 u46 (
    .in({block46_in_hi, block44_out_xnor}),
    .out(block46_out)
  );

  ref_block47 u47 (
    .in({block47_in_hi, block44_out_nor}),
    .out(block47_out)
  );

  ref_block48 u48 (
    .a(block44_out_and),
    .b(block44_out_xor),
    .c(block46_out[0]),
    .d(block44_out_or),
    .out(block48_out),
    .out_n(block48_out_n)
  );

endmodule
