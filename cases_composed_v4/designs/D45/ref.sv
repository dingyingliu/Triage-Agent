
module ref_block1 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block2 (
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



module ref_block3 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block4 (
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



module ref_block7 (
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



module ref_block8 (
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


module RefModule (
  input clk,
  input reset,
  input [99:0] block1_in,
  input block3_b,
  input block3_c,
  input block3_d,
  input block5_b,
  input block6_x2,
  input block7_b,
  output block8_walk_left,
  output block8_walk_right,
  output block8_aaah,
  output block8_digging
);

  wire [99:0] block1_out_both;
  wire [99:0] block1_out_any;
  wire [99:0] block1_out_different;
  wire [7:0] block2_q;
  wire [24:0] block3_out;
  wire [1:0] block4_next_state;
  wire block4_out;
  wire block5_out_assign;
  wire block5_out_alwaysblock;
  wire block6_f;
  wire block7_q;
  wire block7_state;

  ref_block1 u1 (
    .in(block1_in),
    .out_both(block1_out_both),
    .out_any(block1_out_any),
    .out_different(block1_out_different)
  );

  ref_block2 u2 (
    .clk(clk),
    .reset(reset),
    .d(block1_out_both[7:0]),
    .q(block2_q)
  );

  ref_block3 u3 (
    .a(block1_out_any[0]),
    .b(block3_b),
    .c(block3_c),
    .d(block3_d),
    .e(block1_out_different[0]),
    .out(block3_out)
  );

  ref_block4 u4 (
    .in(block2_q[0]),
    .state(block3_out[1:0]),
    .next_state(block4_next_state),
    .out(block4_out)
  );

  ref_block5 u5 (
    .a(block4_out),
    .b(block5_b),
    .out_assign(block5_out_assign),
    .out_alwaysblock(block5_out_alwaysblock)
  );

  ref_block6 u6 (
    .x3(block4_next_state[0]),
    .x2(block6_x2),
    .x1(block5_out_alwaysblock),
    .f(block6_f)
  );

  ref_block7 u7 (
    .clk(clk),
    .a(block6_f),
    .b(block7_b),
    .q(block7_q),
    .state(block7_state)
  );

  ref_block8 u8 (
    .clk(clk),
    .areset(reset),
    .bump_left(block7_state),
    .bump_right(block7_q),
    .ground(block5_out_assign),
    .dig(block4_next_state[0]),
    .walk_left(block8_walk_left),
    .walk_right(block8_walk_right),
    .aaah(block8_aaah),
    .digging(block8_digging)
  );

endmodule
