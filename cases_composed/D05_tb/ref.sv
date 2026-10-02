
module ref_block1 (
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



module ref_block2 (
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



module ref_block3 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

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



module ref_block6 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block7 (
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block8 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block9 (
  input  [99:0] in,
  output [99:0] out_both,
  output [99:0] out_any,
  output [99:0] out_different
);

  assign out_both = { 1'b0, (in[98:0] & in[99:1]) };

  assign out_any = { (in[98:0] | in[99:1]), 1'b0 };

  assign out_different = in ^ { in[0], in[99:1] };

endmodule



module ref_block10 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_bump_left,
  input block1_bump_right,
  input block1_ground,
  input block1_dig,
  input [6:0] block2_d_hi,
  input [6:0] block3_in_hi,
  input block4_a,
  input [2:0] block5_b,
  input [1023:0] block6_in,
  input [6:0] block6_sel_hi,
  input [93:0] block7_in_hi,
  input block8_j,
  input [98:0] block9_in_hi,
  input block10_a,
  output [2:0] block5_out_or_bitwise,
  output [3:0] block6_out,
  output [99:0] block7_out,
  output [99:0] block9_out_both,
  output [99:0] block9_out_any,
  output [99:0] block9_out_different,
  output block10_out_assign,
  output block10_out_alwaysblock
);

  wire block1_walk_left;
  wire block1_walk_right;
  wire block1_aaah;
  wire block1_digging;
  wire [7:0] block2_q;
  wire [7:0] block3_out;
  wire block4_out;
  wire block5_out_or_logical;
  wire [5:0] block5_out_not;
  wire block8_Q;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_bump_left),
    .bump_right(block1_bump_right),
    .ground(block1_ground),
    .dig(block1_dig),
    .walk_left(block1_walk_left),
    .walk_right(block1_walk_right),
    .aaah(block1_aaah),
    .digging(block1_digging)
  );

  ref_block2 u2 (
    .clk(clk),
    .areset(reset),
    .d({block2_d_hi, block1_walk_left}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block1_digging}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .a(block4_a),
    .b(block3_out[0]),
    .c(block1_aaah),
    .out(block4_out)
  );

  ref_block5 u5 (
    .a(block2_q[2:0]),
    .b(block5_b),
    .out_or_bitwise(block5_out_or_bitwise),
    .out_or_logical(block5_out_or_logical),
    .out_not(block5_out_not)
  );

  ref_block6 u6 (
    .in(block6_in),
    .sel({block6_sel_hi, block4_out}),
    .out(block6_out)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block5_out_not}),
    .out(block7_out)
  );

  ref_block8 u8 (
    .clk(clk),
    .j(block8_j),
    .k(block1_walk_right),
    .Q(block8_Q)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_Q}),
    .out_both(block9_out_both),
    .out_any(block9_out_any),
    .out_different(block9_out_different)
  );

  ref_block10 u10 (
    .a(block10_a),
    .b(block5_out_or_logical),
    .out_assign(block10_out_assign),
    .out_alwaysblock(block10_out_alwaysblock)
  );

endmodule
