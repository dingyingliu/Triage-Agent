
module ref_block1 (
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



module ref_block2 (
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



module ref_block3 (
  input a,
  input b,
  input c,
  input d,
  output out
);

  assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d);

endmodule



module ref_block4 (
  input [2:0] in,
  output [1:0] out
);

  assign out = in[0]+in[1]+in[2];

endmodule



module ref_block5 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule



module ref_block6 (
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



module ref_block10 (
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



module ref_block11 (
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



module ref_block12 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

endmodule



module ref_block13 (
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



module ref_block14 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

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



module ref_block17 (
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



module ref_block20 (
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



module ref_block23 (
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



module ref_block24 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block25 (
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



module ref_block26 (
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



module ref_block27 (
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
      q <=
      ~((q[$bits(q)-1:1] & q[$bits(q)-1:0] & {q[$bits(q)-2:0], 1'b0}) |
      (~q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) |
      (q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) )
      ;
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



module ref_block31 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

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
  input [7:0] in,
  output [31:0] out
);

  assign out = { {24{in[7]}}, in };

endmodule



module ref_block36 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule


module RefModule (
  input clk,
  input reset,
  input [3:0] block1_x,
  input [1:0] block2_sel_hi,
  input [2:0] block2_data0_hi,
  input [2:0] block2_data1_hi,
  input [2:0] block2_data2_hi,
  input [2:0] block2_data3_hi,
  input [2:0] block2_data4_hi,
  input [2:0] block2_data5_hi,
  input block3_b,
  input block3_c,
  input [1:0] block4_in_hi,
  input block5_a,
  input block6_predict_taken,
  input block6_train_mispredicted,
  input block6_train_taken,
  input [30:0] block6_train_history_hi,
  input [6:0] block8_a_hi,
  input [5:0] block8_b_hi,
  input [6:0] block9_in_hi,
  input [1:0] block10_state,
  input [1022:0] block14_in_hi,
  input [6:0] block14_sel_hi,
  input [95:0] block15_in_hi,
  input block16_bump_left,
  input [6:0] block18_a_hi,
  input [7:0] block18_b,
  input [3:0] block18_c_hi,
  input [6:0] block18_d_hi,
  input block19_a,
  input [14:0] block20_a_hi,
  input [14:0] block20_b_hi,
  input [15:0] block20_c,
  input [15:0] block20_d,
  input [14:0] block20_e_hi,
  input [15:0] block20_f,
  input [15:0] block20_g,
  input [14:0] block20_h_hi,
  input [14:0] block20_i_hi,
  input [2:0] block20_sel_hi,
  input [6:0] block21_d_hi,
  input block22_x3,
  input [510:0] block23_data_hi,
  input block24_b,
  input [1:0] block25_a_hi,
  input [2:0] block25_b,
  input [4:0] block26_d_hi,
  input [6:0] block27_code_hi,
  input block28_load,
  input [507:0] block28_data_hi,
  input [6:0] block30_d_hi,
  input [2:0] block31_in_hi,
  input [98:0] block32_in_hi,
  input block33_too_cold,
  input [98:0] block34_in_hi,
  input block36_x,
  output block29_out_assign,
  output block31_out_xor,
  output block32_out_xor,
  output block33_heater,
  output block33_aircon,
  output block33_fan,
  output [99:0] block34_out_different,
  output [31:0] block35_out,
  output block36_z
);

  wire block1_f;
  wire [3:0] block2_out;
  wire block3_out;
  wire [1:0] block4_out;
  wire block5_out_assign;
  wire block5_out_alwaysblock;
  wire [31:0] block6_predict_history;
  wire block7_out;
  wire [7:0] block8_s;
  wire block8_overflow;
  wire block9_done;
  wire [1:0] block10_next_state;
  wire block10_out;
  wire block11_out;
  wire block12_out;
  wire block13_out;
  wire block13_out_n;
  wire [3:0] block14_out;
  wire [99:0] block15_out;
  wire block16_walk_left;
  wire block16_walk_right;
  wire block16_aaah;
  wire block16_digging;
  wire [3:0] block17_q;
  wire [7:0] block18_min;
  wire block19_out_and;
  wire block19_out_or;
  wire block19_out_xor;
  wire block19_out_nand;
  wire block19_out_nor;
  wire block19_out_xnor;
  wire block19_out_anotb;
  wire [15:0] block20_out;
  wire [7:0] block21_q;
  wire block22_f;
  wire [511:0] block23_q;
  wire block24_q;
  wire [2:0] block25_out_or_bitwise;
  wire block25_out_or_logical;
  wire [5:0] block25_out_not;
  wire [7:0] block26_q;
  wire [3:0] block27_out;
  wire block27_valid;
  wire [511:0] block28_q;
  wire block29_out_always_comb;
  wire block29_out_always_ff;
  wire [7:0] block30_q;
  wire block31_out_and;
  wire block31_out_or;
  wire [99:0] block34_out_both;
  wire [99:0] block34_out_any;

  ref_block1 u1 (
    .x(block1_x),
    .f(block1_f)
  );

  ref_block2 u2 (
    .sel({block2_sel_hi, block1_f}),
    .data0({block2_data0_hi, block1_f}),
    .data1({block2_data1_hi, block1_f}),
    .data2({block2_data2_hi, block1_f}),
    .data3({block2_data3_hi, block1_f}),
    .data4({block2_data4_hi, block1_f}),
    .data5({block2_data5_hi, block1_f}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block2_out[0]),
    .b(block3_b),
    .c(block3_c),
    .d(block2_out[0]),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out}),
    .out(block4_out)
  );

  ref_block5 u5 (
    .a(block5_a),
    .b(block4_out[0]),
    .out_assign(block5_out_assign),
    .out_alwaysblock(block5_out_alwaysblock)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .predict_valid(block5_out_assign),
    .predict_taken(block6_predict_taken),
    .train_mispredicted(block6_train_mispredicted),
    .train_taken(block6_train_taken),
    .train_history({block6_train_history_hi, block5_out_alwaysblock}),
    .predict_history(block6_predict_history)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .in(block6_predict_history[0]),
    .out(block7_out)
  );

  ref_block8 u8 (
    .a({block8_a_hi, block7_out}),
    .b({block8_b_hi, block4_out}),
    .s(block8_s),
    .overflow(block8_overflow)
  );

  ref_block9 u9 (
    .clk(clk),
    .reset(reset),
    .in({block9_in_hi, block8_overflow}),
    .done(block9_done)
  );

  ref_block10 u10 (
    .in(block9_done),
    .state(block10_state),
    .next_state(block10_next_state),
    .out(block10_out)
  );

  ref_block11 u11 (
    .clk(clk),
    .reset(reset),
    .in(block10_out),
    .out(block11_out)
  );

  ref_block12 u12 (
    .a(block10_next_state[0]),
    .b(block8_s[0]),
    .c(block11_out),
    .out(block12_out)
  );

  ref_block13 u13 (
    .a(block12_out),
    .b(block2_out[0]),
    .c(block9_done),
    .d(block12_out),
    .out(block13_out),
    .out_n(block13_out_n)
  );

  ref_block14 u14 (
    .in({block14_in_hi, block13_out_n}),
    .sel({block14_sel_hi, block13_out}),
    .out(block14_out)
  );

  ref_block15 u15 (
    .in({block15_in_hi, block14_out}),
    .out(block15_out)
  );

  ref_block16 u16 (
    .clk(clk),
    .areset(reset),
    .bump_left(block16_bump_left),
    .bump_right(block15_out[0]),
    .ground(block13_out),
    .dig(block3_out),
    .walk_left(block16_walk_left),
    .walk_right(block16_walk_right),
    .aaah(block16_aaah),
    .digging(block16_digging)
  );

  ref_block17 u17 (
    .clk(clk),
    .reset(reset),
    .q(block17_q)
  );

  ref_block18 u18 (
    .a({block18_a_hi, block16_walk_left}),
    .b(block18_b),
    .c({block18_c_hi, block17_q}),
    .d({block18_d_hi, block16_digging}),
    .min(block18_min)
  );

  ref_block19 u19 (
    .a(block19_a),
    .b(block18_min[0]),
    .out_and(block19_out_and),
    .out_or(block19_out_or),
    .out_xor(block19_out_xor),
    .out_nand(block19_out_nand),
    .out_nor(block19_out_nor),
    .out_xnor(block19_out_xnor),
    .out_anotb(block19_out_anotb)
  );

  ref_block20 u20 (
    .a({block20_a_hi, block19_out_xnor}),
    .b({block20_b_hi, block19_out_nor}),
    .c(block20_c),
    .d(block20_d),
    .e({block20_e_hi, block16_aaah}),
    .f(block20_f),
    .g(block20_g),
    .h({block20_h_hi, block16_walk_right}),
    .i({block20_i_hi, block19_out_and}),
    .sel({block20_sel_hi, block19_out_anotb}),
    .out(block20_out)
  );

  ref_block21 u21 (
    .clk(clk),
    .areset(reset),
    .d({block21_d_hi, block19_out_xor}),
    .q(block21_q)
  );

  ref_block22 u22 (
    .x3(block22_x3),
    .x2(block19_out_nand),
    .x1(block19_out_or),
    .f(block22_f)
  );

  ref_block23 u23 (
    .clk(clk),
    .load(block21_q[0]),
    .data({block23_data_hi, block22_f}),
    .q(block23_q)
  );

  ref_block24 u24 (
    .a(block23_q[0]),
    .b(block24_b),
    .c(block20_out[0]),
    .d(block3_out),
    .q(block24_q)
  );

  ref_block25 u25 (
    .a({block25_a_hi, block24_q}),
    .b(block25_b),
    .out_or_bitwise(block25_out_or_bitwise),
    .out_or_logical(block25_out_or_logical),
    .out_not(block25_out_not)
  );

  ref_block26 u26 (
    .clk(clk),
    .reset(reset),
    .d({block26_d_hi, block25_out_or_bitwise}),
    .q(block26_q)
  );

  ref_block27 u27 (
    .code({block27_code_hi, block25_out_or_logical}),
    .out(block27_out),
    .valid(block27_valid)
  );

  ref_block28 u28 (
    .clk(clk),
    .load(block28_load),
    .data({block28_data_hi, block27_out}),
    .q(block28_q)
  );

  ref_block29 u29 (
    .clk(clk),
    .a(block26_q[0]),
    .b(block28_q[0]),
    .out_assign(block29_out_assign),
    .out_always_comb(block29_out_always_comb),
    .out_always_ff(block29_out_always_ff)
  );

  ref_block30 u30 (
    .clk(clk),
    .reset(reset),
    .d({block30_d_hi, block29_out_always_comb}),
    .q(block30_q)
  );

  ref_block31 u31 (
    .in({block31_in_hi, block29_out_always_ff}),
    .out_and(block31_out_and),
    .out_or(block31_out_or),
    .out_xor(block31_out_xor)
  );

  ref_block32 u32 (
    .in({block32_in_hi, block31_out_or}),
    .out_and(),
    .out_or(),
    .out_xor(block32_out_xor)
  );

  ref_block33 u33 (
    .mode(block25_out_not[0]),
    .too_cold(block33_too_cold),
    .too_hot(block31_out_and),
    .fan_on(block30_q[0]),
    .heater(block33_heater),
    .aircon(block33_aircon),
    .fan(block33_fan)
  );

  ref_block34 u34 (
    .in({block34_in_hi, block27_valid}),
    .out_both(block34_out_both),
    .out_any(block34_out_any),
    .out_different(block34_out_different)
  );

  ref_block35 u35 (
    .in(block34_out_any[7:0]),
    .out(block35_out)
  );

  ref_block36 u36 (
    .x(block36_x),
    .y(block34_out_both[0]),
    .z(block36_z)
  );

endmodule
