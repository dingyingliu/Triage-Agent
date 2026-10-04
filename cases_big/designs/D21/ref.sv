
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
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block3 (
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



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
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



module ref_block7 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block8 (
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



module ref_block9 (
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



module ref_block10 (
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



module ref_block11 (
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block12 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block13 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block14 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule



module ref_block15 (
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



module ref_block16 (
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



module ref_block17 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block18 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule



module ref_block19 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block20 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  assign {cout, sum} = a+b+cin;

endmodule



module ref_block21 (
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



module ref_block22 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block23 (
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



module ref_block24 (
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



module ref_block25 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block26 (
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



module ref_block27 (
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



module ref_block28 (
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



module ref_block29 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block30 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block31 (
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



module ref_block32 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block33 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block34 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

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



module ref_block37 (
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



module ref_block38 (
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



module ref_block39 (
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
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block42 (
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



module ref_block43 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block44 (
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



module ref_block45 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block46 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule



module ref_block47 (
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
  input [7:0] block1_in,
  input [28:0] block2_in_hi,
  input block3_load,
  input [479:0] block3_data_hi,
  input [7:0] block4_b,
  input [4:0] block4_c_hi,
  input block5_x2,
  input block7_in1,
  input block7_in2,
  input [2:0] block8_in_hi,
  input block9_a_hi,
  input [2:0] block9_b,
  input [1:0] block10_sel_hi,
  input [3:0] block10_data0,
  input block10_data1_hi,
  input [2:0] block10_data3_hi,
  input [3:0] block10_data5,
  input [3:0] block11_in_hi,
  input block13_b,
  input block14_A_hi,
  input [1:0] block15_a_hi,
  input block17_a,
  input block17_c,
  input block17_d,
  input block18_c,
  input block21_state_hi,
  input [253:0] block22_in_hi,
  input block23_bump_left,
  input block23_ground,
  input block23_dig,
  input block24_train_mispredicted,
  input [30:0] block24_train_history_hi,
  input [2:0] block28_x_hi,
  input [1:0] block29_in_hi,
  input block30_a,
  input block30_b,
  input block30_c,
  input [3:0] block31_code_hi,
  input [95:0] block32_in_hi,
  input [1022:0] block33_in_hi,
  input [7:0] block33_sel,
  input block34_a,
  input block34_b,
  input block35_p1b,
  input block35_p1d,
  input block35_p1e,
  input [6:0] block36_in_hi,
  input block37_mode,
  input block37_fan_on,
  input block38_a,
  input [510:0] block39_data_hi,
  input [6:0] block40_d_hi,
  input [6:0] block41_a_hi,
  input [98:0] block43_in_hi,
  input [15:0] block44_a,
  input [15:0] block44_b,
  input [14:0] block44_d_hi,
  input [15:0] block44_f,
  input [14:0] block44_g_hi,
  input [14:0] block44_i_hi,
  input [2:0] block44_sel_hi,
  input [6:0] block47_d_hi,
  input block48_d,
  output block42_out_always_comb,
  output block45_out_or,
  output block46_out_alwaysblock,
  output [7:0] block47_q,
  output block48_out,
  output block48_out_n
);

  wire [2:0] block1_pos;
  wire [31:0] block2_out;
  wire [511:0] block3_q;
  wire [7:0] block4_min;
  wire block5_f;
  wire block6_z;
  wire block7_out;
  wire [1:0] block8_pos;
  wire [2:0] block9_out_or_bitwise;
  wire block9_out_or_logical;
  wire [5:0] block9_out_not;
  wire [3:0] block10_out;
  wire [31:0] block11_out;
  wire [7:0] block12_out;
  wire block13_q;
  wire block14_z;
  wire [15:0] block15_q;
  wire block16_q;
  wire block16_state;
  wire [24:0] block17_out;
  wire block18_q;
  wire block19_z;
  wire block20_cout;
  wire block20_sum;
  wire [1:0] block21_next_state;
  wire block21_out;
  wire [7:0] block22_out;
  wire block23_walk_left;
  wire block23_walk_right;
  wire block23_aaah;
  wire block23_digging;
  wire [31:0] block24_predict_history;
  wire block25_Q;
  wire block26_out;
  wire [3:0] block27_q;
  wire block28_f;
  wire [1:0] block29_out;
  wire block30_out;
  wire [3:0] block31_out;
  wire block31_valid;
  wire [99:0] block32_out;
  wire [3:0] block33_out;
  wire block34_out;
  wire block35_p1y;
  wire block35_p2y;
  wire block36_done;
  wire block37_heater;
  wire block37_aircon;
  wire block37_fan;
  wire block38_out_and;
  wire block38_out_or;
  wire block38_out_xor;
  wire block38_out_nand;
  wire block38_out_nor;
  wire block38_out_xnor;
  wire block38_out_anotb;
  wire [511:0] block39_q;
  wire [7:0] block40_q;
  wire [7:0] block41_s;
  wire block41_overflow;
  wire block42_out_assign;
  wire block42_out_always_ff;
  wire [99:0] block43_out_both;
  wire [99:0] block43_out_any;
  wire [99:0] block43_out_different;
  wire [15:0] block44_out;
  wire block45_out_and;
  wire block45_out_xor;
  wire block46_out_assign;

  ref_block1 u1 (
    .in(block1_in),
    .pos(block1_pos)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_pos}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .clk(clk),
    .load(block3_load),
    .data({block3_data_hi, block2_out}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .a(block3_q[7:0]),
    .b(block4_b),
    .c({block4_c_hi, block1_pos}),
    .d(block2_out[7:0]),
    .min(block4_min)
  );

  ref_block5 u5 (
    .x3(block4_min[0]),
    .x2(block5_x2),
    .x1(block1_pos[0]),
    .f(block5_f)
  );

  ref_block6 u6 (
    .clk(clk),
    .x(block5_f),
    .z(block6_z)
  );

  ref_block7 u7 (
    .in1(block7_in1),
    .in2(block7_in2),
    .in3(block6_z),
    .out(block7_out)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_out}),
    .pos(block8_pos)
  );

  ref_block9 u9 (
    .a({block9_a_hi, block8_pos}),
    .b(block9_b),
    .out_or_bitwise(block9_out_or_bitwise),
    .out_or_logical(block9_out_or_logical),
    .out_not(block9_out_not)
  );

  ref_block10 u10 (
    .sel({block10_sel_hi, block9_out_or_logical}),
    .data0(block10_data0),
    .data1({block10_data1_hi, block9_out_or_bitwise}),
    .data2(block9_out_not[3:0]),
    .data3({block10_data3_hi, block5_f}),
    .data4(block2_out[3:0]),
    .data5(block10_data5),
    .out(block10_out)
  );

  ref_block11 u11 (
    .in({block11_in_hi, block10_out}),
    .out(block11_out)
  );

  ref_block12 u12 (
    .in(block11_out[7:0]),
    .out(block12_out)
  );

  ref_block13 u13 (
    .a(block12_out[0]),
    .b(block13_b),
    .c(block10_out[0]),
    .d(block2_out[0]),
    .q(block13_q)
  );

  ref_block14 u14 (
    .A({block14_A_hi, block13_q}),
    .B(block9_out_or_bitwise[1:0]),
    .z(block14_z)
  );

  ref_block15 u15 (
    .a({block15_a_hi, block14_z}),
    .q(block15_q)
  );

  ref_block16 u16 (
    .clk(clk),
    .a(block15_q[0]),
    .b(block6_z),
    .q(block16_q),
    .state(block16_state)
  );

  ref_block17 u17 (
    .a(block17_a),
    .b(block16_state),
    .c(block17_c),
    .d(block17_d),
    .e(block16_q),
    .out(block17_out)
  );

  ref_block18 u18 (
    .a(block17_out[0]),
    .b(block3_q[0]),
    .c(block18_c),
    .d(block7_out),
    .q(block18_q)
  );

  ref_block19 u19 (
    .x(block18_q),
    .y(block2_out[0]),
    .z(block19_z)
  );

  ref_block20 u20 (
    .a(block19_z),
    .b(block2_out[0]),
    .cin(block7_out),
    .cout(block20_cout),
    .sum(block20_sum)
  );

  ref_block21 u21 (
    .in(block20_sum),
    .state({block21_state_hi, block20_cout}),
    .next_state(block21_next_state),
    .out(block21_out)
  );

  ref_block22 u22 (
    .in({block22_in_hi, block21_out}),
    .out(block22_out)
  );

  ref_block23 u23 (
    .clk(clk),
    .areset(reset),
    .bump_left(block23_bump_left),
    .bump_right(block21_next_state[0]),
    .ground(block23_ground),
    .dig(block23_dig),
    .walk_left(block23_walk_left),
    .walk_right(block23_walk_right),
    .aaah(block23_aaah),
    .digging(block23_digging)
  );

  ref_block24 u24 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block23_walk_left),
    .predict_taken(block23_walk_right),
    .train_mispredicted(block24_train_mispredicted),
    .train_taken(block22_out[0]),
    .train_history({block24_train_history_hi, block23_aaah}),
    .predict_history(block24_predict_history)
  );

  ref_block25 u25 (
    .clk(clk),
    .j(block24_predict_history[0]),
    .k(block23_digging),
    .Q(block25_Q)
  );

  ref_block26 u26 (
    .a(block25_Q),
    .b(block8_pos[0]),
    .c(block10_out[0]),
    .d(block4_min[0]),
    .out(block26_out)
  );

  ref_block27 u27 (
    .clk(clk),
    .reset(reset),
    .q(block27_q)
  );

  ref_block28 u28 (
    .x({block28_x_hi, block26_out}),
    .f(block28_f)
  );

  ref_block29 u29 (
    .in({block29_in_hi, block28_f}),
    .out(block29_out)
  );

  ref_block30 u30 (
    .a(block30_a),
    .b(block30_b),
    .c(block30_c),
    .d(block29_out[0]),
    .out(block30_out)
  );

  ref_block31 u31 (
    .code({block31_code_hi, block27_q}),
    .out(block31_out),
    .valid(block31_valid)
  );

  ref_block32 u32 (
    .in({block32_in_hi, block31_out}),
    .out(block32_out)
  );

  ref_block33 u33 (
    .in({block33_in_hi, block30_out}),
    .sel(block33_sel),
    .out(block33_out)
  );

  ref_block34 u34 (
    .a(block34_a),
    .b(block34_b),
    .c(block31_valid),
    .out(block34_out)
  );

  ref_block35 u35 (
    .p1a(block32_out[0]),
    .p1b(block35_p1b),
    .p1c(block34_out),
    .p1d(block35_p1d),
    .p1e(block35_p1e),
    .p1f(block33_out[0]),
    .p2a(block22_out[0]),
    .p2b(block1_pos[0]),
    .p2c(block6_z),
    .p2d(block31_valid),
    .p1y(block35_p1y),
    .p2y(block35_p2y)
  );

  ref_block36 u36 (
    .clk(clk),
    .reset(reset),
    .in({block36_in_hi, block35_p2y}),
    .done(block36_done)
  );

  ref_block37 u37 (
    .mode(block37_mode),
    .too_cold(block35_p1y),
    .too_hot(block36_done),
    .fan_on(block37_fan_on),
    .heater(block37_heater),
    .aircon(block37_aircon),
    .fan(block37_fan)
  );

  ref_block38 u38 (
    .a(block38_a),
    .b(block37_heater),
    .out_and(block38_out_and),
    .out_or(block38_out_or),
    .out_xor(block38_out_xor),
    .out_nand(block38_out_nand),
    .out_nor(block38_out_nor),
    .out_xnor(block38_out_xnor),
    .out_anotb(block38_out_anotb)
  );

  ref_block39 u39 (
    .clk(clk),
    .load(block38_out_xor),
    .data({block39_data_hi, block38_out_nand}),
    .q(block39_q)
  );

  ref_block40 u40 (
    .clk(clk),
    .areset(reset),
    .d({block40_d_hi, block37_aircon}),
    .q(block40_q)
  );

  ref_block41 u41 (
    .a({block41_a_hi, block38_out_or}),
    .b(block40_q),
    .s(block41_s),
    .overflow(block41_overflow)
  );

  ref_block42 u42 (
    .clk(clk),
    .a(block38_out_nor),
    .b(block38_out_and),
    .out_assign(block42_out_assign),
    .out_always_comb(block42_out_always_comb),
    .out_always_ff(block42_out_always_ff)
  );

  ref_block43 u43 (
    .in({block43_in_hi, block37_fan}),
    .out_both(block43_out_both),
    .out_any(block43_out_any),
    .out_different(block43_out_different)
  );

  ref_block44 u44 (
    .a(block44_a),
    .b(block44_b),
    .c(block43_out_any[15:0]),
    .d({block44_d_hi, block38_out_anotb}),
    .e(block39_q[15:0]),
    .f(block44_f),
    .g({block44_g_hi, block41_overflow}),
    .h(block43_out_both[15:0]),
    .i({block44_i_hi, block38_out_xnor}),
    .sel({block44_sel_hi, block42_out_always_ff}),
    .out(block44_out)
  );

  ref_block45 u45 (
    .in(block43_out_different[3:0]),
    .out_and(block45_out_and),
    .out_or(block45_out_or),
    .out_xor(block45_out_xor)
  );

  ref_block46 u46 (
    .a(block45_out_xor),
    .b(block41_s[0]),
    .out_assign(block46_out_assign),
    .out_alwaysblock(block46_out_alwaysblock)
  );

  ref_block47 u47 (
    .clk(clk),
    .reset(reset),
    .d({block47_d_hi, block45_out_and}),
    .q(block47_q)
  );

  ref_block48 u48 (
    .a(block44_out[0]),
    .b(block42_out_assign),
    .c(block46_out_assign),
    .d(block48_d),
    .out(block48_out),
    .out_n(block48_out_n)
  );

endmodule
