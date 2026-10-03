
module ref_block1 (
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



module ref_block2 (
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



module ref_block3 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block4 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block5 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block6 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block7 (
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



module ref_block8 (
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


module RefModule (
  input clk,
  input reset,
  input [15:0] block1_a,
  input [15:0] block1_b,
  input [15:0] block1_c,
  input [15:0] block1_d,
  input [15:0] block1_e,
  input [15:0] block1_f,
  input [15:0] block1_g,
  input [15:0] block1_h,
  input [15:0] block1_i,
  input [3:0] block1_sel,
  input block2_dig,
  input [98:0] block3_in_hi,
  input [7:0] block4_a,
  input [6:0] block4_b_hi,
  input block5_y,
  input [1:0] block7_a_hi,
  input block9_a,
  input block9_b,
  input block9_c,
  output block2_walk_left,
  output block2_digging,
  output [7:0] block6_out,
  output [15:0] block7_q,
  output [3:0] block8_q,
  output block9_out
);

  wire [15:0] block1_out;
  wire block2_walk_right;
  wire block2_aaah;
  wire block3_out_xor;
  wire [7:0] block4_s;
  wire block4_overflow;
  wire block5_z;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .e(block1_e),
    .f(block1_f),
    .g(block1_g),
    .h(block1_h),
    .i(block1_i),
    .sel(block1_sel),
    .out(block1_out)
  );

  ref_block2 u2 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_out[0]),
    .bump_right(block1_out[0]),
    .ground(block1_out[0]),
    .dig(block2_dig),
    .walk_left(block2_walk_left),
    .walk_right(block2_walk_right),
    .aaah(block2_aaah),
    .digging(block2_digging)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_walk_right}),
    .out_and(),
    .out_or(),
    .out_xor(block3_out_xor)
  );

  ref_block4 u4 (
    .a(block4_a),
    .b({block4_b_hi, block2_aaah}),
    .s(block4_s),
    .overflow(block4_overflow)
  );

  ref_block5 u5 (
    .x(block4_overflow),
    .y(block5_y),
    .z(block5_z)
  );

  ref_block6 u6 (
    .in(block4_s),
    .out(block6_out)
  );

  ref_block7 u7 (
    .a({block7_a_hi, block3_out_xor}),
    .q(block7_q)
  );

  ref_block8 u8 (
    .clk(clk),
    .reset(reset),
    .q(block8_q)
  );

  ref_block9 u9 (
    .a(block9_a),
    .b(block9_b),
    .c(block9_c),
    .d(block5_z),
    .out(block9_out)
  );

endmodule
