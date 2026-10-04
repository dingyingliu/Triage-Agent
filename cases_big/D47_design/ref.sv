
module ref_block1 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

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
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block7 (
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



module ref_block8 (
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



module ref_block9 (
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



module ref_block10 (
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



module ref_block11 (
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



module ref_block12 (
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



module ref_block13 (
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



module ref_block14 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block15 (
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



module ref_block18 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block19 (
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



module ref_block20 (
  input in1,
  input in2,
  input in3,
  output logic out
);

  assign out = (~(in1 ^ in2)) ^ in3;

endmodule



module ref_block21 (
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



module ref_block22 (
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



module ref_block23 (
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



module ref_block24 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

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
      q <= q[$bits(q)-1:1] ^ {q[$bits(q)-2:0], 1'b0} ;
    end
  end

endmodule



module ref_block26 (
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



module ref_block27 (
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



module ref_block28 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule



module ref_block29 (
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



module ref_block30 (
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
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block33 (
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



module ref_block34 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block35 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule



module ref_block36 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block37 (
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



module ref_block38 (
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



module ref_block39 (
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



module ref_block40 (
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
  input block1_x,
  input block1_y,
  input block3_b,
  input [2:0] block4_in_hi,
  input [95:0] block6_in_hi,
  input block8_c,
  input [6:0] block10_in_hi,
  input block11_a,
  input block11_b,
  input block11_c,
  input block12_train_mispredicted,
  input block12_train_taken,
  input [30:0] block12_train_history_hi,
  input [503:0] block13_data_hi,
  input block16_in,
  input block16_state_hi,
  input block18_a,
  input block18_c,
  input block21_x3,
  input block21_x1,
  input [6:0] block22_a_hi,
  input [6:0] block22_b_hi,
  input [6:0] block22_c_hi,
  input [7:0] block22_d,
  input block24_c,
  input block24_d,
  input [411:0] block25_data_hi,
  input block26_mode,
  input block26_fan_on,
  input [1:0] block27_sel_hi,
  input [3:0] block27_data0,
  input [2:0] block27_data1_hi,
  input [2:0] block27_data2_hi,
  input [1:0] block27_data4_hi,
  input [3:0] block27_data5,
  input block28_a,
  input [6:0] block30_d_hi,
  input [7:0] block32_a,
  input [3:0] block32_b_hi,
  input [14:0] block33_a_hi,
  input [7:0] block33_b_hi,
  input [14:0] block33_c_hi,
  input [14:0] block33_d_hi,
  input [14:0] block33_e_hi,
  input [15:0] block33_f,
  input [13:0] block33_g_hi,
  input [7:0] block33_h_hi,
  input [238:0] block34_in_hi,
  input [23:0] block35_in_hi,
  input [1:0] block37_a_hi,
  input [6:0] block39_in_hi,
  output block38_aaah,
  output block40_walk_left,
  output block40_walk_right,
  output block40_aaah
);

  wire block1_z;
  wire block2_out_assign;
  wire block2_out_alwaysblock;
  wire block3_out;
  wire [1:0] block4_pos;
  wire [3:0] block5_q;
  wire [99:0] block6_out_both;
  wire [99:0] block6_out_any;
  wire [99:0] block6_out_different;
  wire [7:0] block7_q;
  wire block8_out;
  wire block8_out_n;
  wire block9_z;
  wire block10_done;
  wire block11_out;
  wire [31:0] block12_predict_history;
  wire [511:0] block13_q;
  wire [1:0] block14_out;
  wire block15_walk_left;
  wire block15_walk_right;
  wire [1:0] block16_next_state;
  wire block16_out;
  wire block17_q;
  wire block17_state;
  wire [24:0] block18_out;
  wire block19_f;
  wire block20_out;
  wire block21_f;
  wire [7:0] block22_min;
  wire block23_out;
  wire block24_out;
  wire [511:0] block25_q;
  wire block26_heater;
  wire block26_aircon;
  wire block26_fan;
  wire [3:0] block27_out;
  wire block28_q;
  wire block29_out;
  wire [7:0] block30_q;
  wire [3:0] block31_out;
  wire block31_valid;
  wire [7:0] block32_s;
  wire block32_overflow;
  wire [15:0] block33_out;
  wire [7:0] block34_out;
  wire [31:0] block35_out;
  wire block36_out_and;
  wire block36_out_or;
  wire block36_out_xor;
  wire [15:0] block37_q;
  wire block38_walk_left;
  wire block38_walk_right;
  wire block38_digging;
  wire [2:0] block39_pos;

  ref_block1 u1 (
    .x(block1_x),
    .y(block1_y),
    .z(block1_z)
  );

  ref_block2 u2 (
    .a(block1_z),
    .b(block1_z),
    .out_assign(block2_out_assign),
    .out_alwaysblock(block2_out_alwaysblock)
  );

  ref_block3 u3 (
    .a(block2_out_assign),
    .b(block3_b),
    .c(block2_out_alwaysblock),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out}),
    .pos(block4_pos)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .q(block5_q)
  );

  ref_block6 u6 (
    .in({block6_in_hi, block5_q}),
    .out_both(block6_out_both),
    .out_any(block6_out_any),
    .out_different(block6_out_different)
  );

  ref_block7 u7 (
    .clk(clk),
    .reset(reset),
    .d(block6_out_different[7:0]),
    .q(block7_q)
  );

  ref_block8 u8 (
    .a(block6_out_both[0]),
    .b(block6_out_any[0]),
    .c(block8_c),
    .d(block7_q[0]),
    .out(block8_out),
    .out_n(block8_out_n)
  );

  ref_block9 u9 (
    .clk(clk),
    .x(block8_out_n),
    .z(block9_z)
  );

  ref_block10 u10 (
    .clk(clk),
    .reset(reset),
    .in({block10_in_hi, block8_out}),
    .done(block10_done)
  );

  ref_block11 u11 (
    .a(block11_a),
    .b(block11_b),
    .c(block11_c),
    .d(block9_z),
    .out(block11_out)
  );

  ref_block12 u12 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block11_out),
    .predict_taken(block4_pos[0]),
    .train_mispredicted(block12_train_mispredicted),
    .train_taken(block12_train_taken),
    .train_history({block12_train_history_hi, block10_done}),
    .predict_history(block12_predict_history)
  );

  ref_block13 u13 (
    .clk(clk),
    .load(block12_predict_history[0]),
    .data({block13_data_hi, block7_q}),
    .q(block13_q)
  );

  ref_block14 u14 (
    .in(block13_q[2:0]),
    .out(block14_out)
  );

  ref_block15 u15 (
    .clk(clk),
    .areset(reset),
    .bump_left(block14_out[0]),
    .bump_right(block12_predict_history[0]),
    .walk_left(block15_walk_left),
    .walk_right(block15_walk_right)
  );

  ref_block16 u16 (
    .in(block16_in),
    .state({block16_state_hi, block15_walk_right}),
    .next_state(block16_next_state),
    .out(block16_out)
  );

  ref_block17 u17 (
    .clk(clk),
    .a(block16_next_state[0]),
    .b(block15_walk_left),
    .q(block17_q),
    .state(block17_state)
  );

  ref_block18 u18 (
    .a(block18_a),
    .b(block16_out),
    .c(block18_c),
    .d(block17_q),
    .e(block17_state),
    .out(block18_out)
  );

  ref_block19 u19 (
    .x(block18_out[3:0]),
    .f(block19_f)
  );

  ref_block20 u20 (
    .in1(block19_f),
    .in2(block11_out),
    .in3(block17_q),
    .out(block20_out)
  );

  ref_block21 u21 (
    .x3(block21_x3),
    .x2(block20_out),
    .x1(block21_x1),
    .f(block21_f)
  );

  ref_block22 u22 (
    .a({block22_a_hi, block21_f}),
    .b({block22_b_hi, block15_walk_left}),
    .c({block22_c_hi, block20_out}),
    .d(block22_d),
    .min(block22_min)
  );

  ref_block23 u23 (
    .clk(clk),
    .areset(reset),
    .in(block22_min[0]),
    .out(block23_out)
  );

  ref_block24 u24 (
    .a(block23_out),
    .b(block19_f),
    .c(block24_c),
    .d(block24_d),
    .out(block24_out)
  );

  ref_block25 u25 (
    .clk(clk),
    .load(block24_out),
    .data({block25_data_hi, block6_out_different}),
    .q(block25_q)
  );

  ref_block26 u26 (
    .mode(block26_mode),
    .too_cold(block25_q[0]),
    .too_hot(block16_next_state[0]),
    .fan_on(block26_fan_on),
    .heater(block26_heater),
    .aircon(block26_aircon),
    .fan(block26_fan)
  );

  ref_block27 u27 (
    .sel({block27_sel_hi, block26_aircon}),
    .data0(block27_data0),
    .data1({block27_data1_hi, block26_fan}),
    .data2({block27_data2_hi, block26_heater}),
    .data3(block6_out_any[3:0]),
    .data4({block27_data4_hi, block4_pos}),
    .data5(block27_data5),
    .out(block27_out)
  );

  ref_block28 u28 (
    .a(block28_a),
    .b(block27_out[0]),
    .c(block16_out),
    .d(block2_out_assign),
    .q(block28_q)
  );

  ref_block29 u29 (
    .clk(clk),
    .reset(reset),
    .in(block28_q),
    .out(block29_out)
  );

  ref_block30 u30 (
    .clk(clk),
    .areset(reset),
    .d({block30_d_hi, block29_out}),
    .q(block30_q)
  );

  ref_block31 u31 (
    .code(block30_q),
    .out(block31_out),
    .valid(block31_valid)
  );

  ref_block32 u32 (
    .a(block32_a),
    .b({block32_b_hi, block31_out}),
    .s(block32_s),
    .overflow(block32_overflow)
  );

  ref_block33 u33 (
    .a({block33_a_hi, block32_overflow}),
    .b({block33_b_hi, block32_s}),
    .c({block33_c_hi, block31_valid}),
    .d({block33_d_hi, block15_walk_right}),
    .e({block33_e_hi, block16_out}),
    .f(block33_f),
    .g({block33_g_hi, block4_pos}),
    .h({block33_h_hi, block32_s}),
    .i(block6_out_both[15:0]),
    .sel(block31_out),
    .out(block33_out)
  );

  ref_block34 u34 (
    .in({block34_in_hi, block33_out}),
    .out(block34_out)
  );

  ref_block35 u35 (
    .in({block35_in_hi, block34_out}),
    .out(block35_out)
  );

  ref_block36 u36 (
    .in(block35_out[3:0]),
    .out_and(block36_out_and),
    .out_or(block36_out_or),
    .out_xor(block36_out_xor)
  );

  ref_block37 u37 (
    .a({block37_a_hi, block36_out_xor}),
    .q(block37_q)
  );

  ref_block38 u38 (
    .clk(clk),
    .areset(reset),
    .bump_left(block36_out_and),
    .bump_right(block37_q[0]),
    .ground(block36_out_or),
    .dig(block17_state),
    .walk_left(block38_walk_left),
    .walk_right(block38_walk_right),
    .aaah(block38_aaah),
    .digging(block38_digging)
  );

  ref_block39 u39 (
    .in({block39_in_hi, block38_walk_left}),
    .pos(block39_pos)
  );

  ref_block40 u40 (
    .clk(clk),
    .areset(reset),
    .bump_left(block38_walk_right),
    .bump_right(block38_digging),
    .ground(block39_pos[0]),
    .walk_left(block40_walk_left),
    .walk_right(block40_walk_right),
    .aaah(block40_aaah)
  );

endmodule
