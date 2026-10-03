module ref_block1 (
  input [7:0] a,
  input [7:0] b,
  input [7:0] c,
  input [7:0] d,
  output [7:0] min
);

  wire [7:0] lo_ab = (b < a) ? b : a;
  wire [7:0] lo_cd = (d < c) ? d : c;
  assign min = (lo_cd < lo_ab) ? lo_cd : lo_ab;

endmodule

module ref_block2 (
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

  reg [6:0] r;
  assign {out_and, out_or, out_xor, out_nand, out_nor, out_xnor, out_anotb} = r;

  always @* begin
    case ({a, b})
      2'b01: r = 7'b0_1_1_1_0_0_0;
      2'b10: r = 7'b0_1_1_1_0_0_1;
      default: r = 7'b1_1_0_0_0_1_0;
    endcase
  end

endmodule

module ref_block3 (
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

  wire t_abc = p1a & p1b & p1c;
  wire t_def = p1d & p1e & p1f;
  wire t_ab = p2a & p2b;
  wire t_cd = p2c & p2d;

  assign p1y = ~(~t_abc & ~t_def);
  assign p2y = ~(~t_ab & ~t_cd);

endmodule

module ref_block4 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  wire [1:0] lo_pair = in[1:0];
  wire [1:0] hi_pair = in[3:2];

  assign out_and = (lo_pair == 2'b11) & (hi_pair == 2'b11);
  assign out_or  = (lo_pair != 2'b00) | (hi_pair != 2'b00);
  assign out_xor = (lo_pair[0] ^ lo_pair[1]) ^ (hi_pair[0] ^ hi_pair[1]);

endmodule

module ref_block5 (
  input clk,
  input [7:0] d,
  input reset,
  output reg [7:0] q
);

  wire [7:0] nxt = d & {8{~reset}};

  initial q = 8'bx;

  always @(posedge clk)
    q <= nxt;

endmodule

module ref_block6 (
  input clk,
  input [7:0] in,
  input reset,
  output done
);

  reg [3:0] oh;

  wire start = in[3];

  wire [3:0] nxt = {
    oh[2],
    oh[1],
    (oh[0] | oh[3]) & start,
    ((oh[0] | oh[3]) & ~start)
  };

  always @(posedge clk) begin
    if (reset) oh <= 4'b0001;
    else oh <= {nxt[3], nxt[2], nxt[1], nxt[0]};
  end

  assign done = oh[3];

endmodule

module ref_block7 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire left_any;
  wire right_any;

  assign left_any  = ~(~a & ~b);
  assign right_any = ~(~c & ~d);
  assign q = left_any & right_any;

endmodule

module ref_block8 (
  input [3:0] in,
  output [1:0] pos
);

  assign pos[1] = ~in[0] & ~in[1] & (in[2] | in[3]);
  assign pos[0] = ~in[0] & (in[1] | (~in[2] & in[3]));

endmodule

module ref_block9 (
  input a,
  input b,
  input cin,
  output cout,
  output sum
);

  wire axb = a ^ b;

  assign sum  = axb ^ cin;
  assign cout = (a & b) | (cin & axb);

endmodule

module ref_block10 (
  input [2:0] a,
  output [15:0] q
);

  wire [15:0] lut [0:7];

  assign lut[0] = 16'h1232;
  assign lut[1] = 16'haee0;
  assign lut[2] = 16'h27d4;
  assign lut[3] = 16'h5a0e;
  assign lut[4] = 16'h2066;
  assign lut[5] = 16'h64ce;
  assign lut[6] = 16'hc526;
  assign lut[7] = 16'h2f19;

  assign q = lut[a];

endmodule

module RefModule (
  input clk,
  input reset,
  input [7:0] block1_a,
  input [7:0] block1_b,
  input [7:0] block1_c,
  input [7:0] block1_d,
  input block2_a,
  input block3_p1a,
  input block3_p1b,
  input block3_p1f,
  input block3_p2c,
  input [2:0] block4_in_hi,
  input [6:0] block5_d_hi,
  input [2:0] block8_in_hi,
  input block9_a,
  input [1:0] block10_a_hi,
  output block9_sum,
  output [15:0] block10_q
);

  wire [7:0] block1_min;
  wire block2_out_and;
  wire block2_out_or;
  wire block2_out_xor;
  wire block2_out_nand;
  wire block2_out_nor;
  wire block2_out_xnor;
  wire block2_out_anotb;
  wire block3_p1y;
  wire block3_p2y;
  wire block4_out_and;
  wire block4_out_or;
  wire block4_out_xor;
  wire [7:0] block5_q;
  wire block6_done;
  wire block7_q;
  wire [1:0] block8_pos;
  wire block9_cout;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .min(block1_min)
  );

  ref_block2 u2 (
    .a(block2_a),
    .b(block1_min[0]),
    .out_and(block2_out_and),
    .out_or(block2_out_or),
    .out_xor(block2_out_xor),
    .out_nand(block2_out_nand),
    .out_nor(block2_out_nor),
    .out_xnor(block2_out_xnor),
    .out_anotb(block2_out_anotb)
  );

  ref_block3 u3 (
    .p1a(block3_p1a),
    .p1b(block3_p1b),
    .p1c(block2_out_xnor),
    .p1d(block2_out_and),
    .p1e(block2_out_anotb),
    .p1f(block3_p1f),
    .p2a(block2_out_nand),
    .p2b(block2_out_xor),
    .p2c(block3_p2c),
    .p2d(block2_out_nor),
    .p1y(block3_p1y),
    .p2y(block3_p2y)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_p1y}),
    .out_and(block4_out_and),
    .out_or(block4_out_or),
    .out_xor(block4_out_xor)
  );

  ref_block5 u5 (
    .clk(clk),
    .reset(reset),
    .d({block5_d_hi, block4_out_or}),
    .q(block5_q)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .in(block5_q),
    .done(block6_done)
  );

  ref_block7 u7 (
    .a(block6_done),
    .b(block4_out_xor),
    .c(block2_out_or),
    .d(block3_p2y),
    .q(block7_q)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block7_q}),
    .pos(block8_pos)
  );

  ref_block9 u9 (
    .a(block9_a),
    .b(block8_pos[0]),
    .cin(block4_out_and),
    .cout(block9_cout),
    .sum(block9_sum)
  );

  ref_block10 u10 (
    .a({block10_a_hi, block9_cout}),
    .q(block10_q)
  );

endmodule
