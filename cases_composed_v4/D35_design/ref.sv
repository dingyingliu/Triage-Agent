
module ref_block1 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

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
      q <=
      ~((q[$bits(q)-1:1] & q[$bits(q)-1:0] & {q[$bits(q)-2:0], 1'b0}) |
      (~q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) |
      (q[$bits(q)-1:1] & ~q[$bits(q)-1:0] & ~{q[$bits(q)-2:0], 1'b0}) )
      ;
    end
  end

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



module ref_block5 (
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



module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block7 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block8 (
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



module ref_block9 (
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



module ref_block10 (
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


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block2_load,
  input [510:0] block2_data_hi,
  input [511:0] block3_data,
  input block5_bump_right,
  input block6_c,
  input block6_d,
  input [74:0] block7_in_hi,
  input [1:0] block8_sel_hi,
  input [3:0] block8_data4,
  input [2:0] block8_data5_hi,
  input block9_a,
  input block9_c,
  input block9_d,
  input [6:0] block10_in_hi,
  input block12_bump_left,
  input block12_dig,
  output block12_walk_left,
  output block12_walk_right,
  output block12_aaah,
  output block12_digging
);

  wire block1_out_assign;
  wire block1_out_alwaysblock;
  wire [511:0] block2_q;
  wire [511:0] block3_q;
  wire [3:0] block4_q;
  wire block5_walk_left;
  wire block5_walk_right;
  wire [24:0] block6_out;
  wire [99:0] block7_out_both;
  wire [99:0] block7_out_any;
  wire [99:0] block7_out_different;
  wire [3:0] block8_out;
  wire block9_out;
  wire [2:0] block10_pos;
  wire block11_out;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .out_assign(block1_out_assign),
    .out_alwaysblock(block1_out_alwaysblock)
  );

  ref_block2 u2 (
    .clk(clk),
    .load(block2_load),
    .data({block2_data_hi, block1_out_assign}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .clk(clk),
    .load(block1_out_alwaysblock),
    .data(block3_data),
    .q(block3_q)
  );

  ref_block4 u4 (
    .clk(clk),
    .reset(reset),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .areset(reset),
    .bump_left(block2_q[0]),
    .bump_right(block5_bump_right),
    .walk_left(block5_walk_left),
    .walk_right(block5_walk_right)
  );

  ref_block6 u6 (
    .a(block4_q[0]),
    .b(block3_q[0]),
    .c(block6_c),
    .d(block6_d),
    .e(block5_walk_left),
    .out(block6_out)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_out}),
    .out_both(block7_out_both),
    .out_any(block7_out_any),
    .out_different(block7_out_different)
  );

  ref_block8 u8 (
    .sel({block8_sel_hi, block5_walk_right}),
    .data0(block7_out_different[3:0]),
    .data1(block7_out_any[3:0]),
    .data2(block7_out_both[3:0]),
    .data3(block7_out_different[3:0]),
    .data4(block8_data4),
    .data5({block8_data5_hi, block5_walk_left}),
    .out(block8_out)
  );

  ref_block9 u9 (
    .a(block9_a),
    .b(block8_out[0]),
    .c(block9_c),
    .d(block9_d),
    .out(block9_out)
  );

  ref_block10 u10 (
    .in({block10_in_hi, block9_out}),
    .pos(block10_pos)
  );

  ref_block11 u11 (
    .clk(clk),
    .reset(reset),
    .in(block10_pos[0]),
    .out(block11_out)
  );

  ref_block12 u12 (
    .clk(clk),
    .areset(reset),
    .bump_left(block12_bump_left),
    .bump_right(block11_out),
    .ground(block7_out_both[0]),
    .dig(block12_dig),
    .walk_left(block12_walk_left),
    .walk_right(block12_walk_right),
    .aaah(block12_aaah),
    .digging(block12_digging)
  );

endmodule
