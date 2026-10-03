
module ref_block1 (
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



module ref_block2 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule



module ref_block3 (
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



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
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



module ref_block7 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule



module ref_block8 (
  input [99:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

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
  input block1_in,
  input block2_b,
  input block2_d,
  input block3_b,
  input [6:0] block4_in_hi,
  input block5_bump_left,
  input [7:0] block6_a,
  input [6:0] block6_b_hi,
  input [7:0] block6_c,
  input [6:0] block6_d_hi,
  input block7_B_hi,
  input [98:0] block8_in_hi,
  input block9_c,
  input [2:0] block10_sel,
  input [3:0] block10_data0,
  input [2:0] block10_data1_hi,
  input [2:0] block10_data2_hi,
  input [2:0] block10_data3_hi,
  input [3:0] block10_data4,
  input [2:0] block10_data5_hi,
  input block11_c,
  input block11_d,
  output block11_out,
  output block11_out_n
);

  wire block1_out;
  wire block2_q;
  wire block3_out_assign;
  wire block3_out_always_comb;
  wire block3_out_always_ff;
  wire [2:0] block4_pos;
  wire block5_walk_left;
  wire block5_walk_right;
  wire block5_aaah;
  wire [7:0] block6_min;
  wire block7_z;
  wire block8_out_xor;
  wire block9_out;
  wire [3:0] block10_out;

  ref_block1 u1 (
    .clk(clk),
    .reset(reset),
    .in(block1_in),
    .out(block1_out)
  );

  ref_block2 u2 (
    .a(block1_out),
    .b(block2_b),
    .c(block1_out),
    .d(block2_d),
    .q(block2_q)
  );

  ref_block3 u3 (
    .clk(clk),
    .a(block2_q),
    .b(block3_b),
    .out_assign(block3_out_assign),
    .out_always_comb(block3_out_always_comb),
    .out_always_ff(block3_out_always_ff)
  );

  ref_block4 u4 (
    .in({block4_in_hi, block3_out_always_comb}),
    .pos(block4_pos)
  );

  ref_block5 u5 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_bump_left),
    .bump_right(block3_out_always_ff),
    .ground(block4_pos[0]),
    .walk_left(block5_walk_left),
    .walk_right(block5_walk_right),
    .aaah(block5_aaah)
  );

  ref_block6 u6 (
    .a(block6_a),
    .b({block6_b_hi, block3_out_assign}),
    .c(block6_c),
    .d({block6_d_hi, block5_aaah}),
    .min(block6_min)
  );

  ref_block7 u7 (
    .A(block6_min[1:0]),
    .B({block7_B_hi, block5_walk_left}),
    .z(block7_z)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block5_walk_right}),
    .out_and(),
    .out_or(),
    .out_xor(block8_out_xor)
  );

  ref_block9 u9 (
    .a(block7_z),
    .b(block8_out_xor),
    .c(block9_c),
    .d(block1_out),
    .out(block9_out)
  );

  ref_block10 u10 (
    .sel(block10_sel),
    .data0(block10_data0),
    .data1({block10_data1_hi, block9_out}),
    .data2({block10_data2_hi, block8_out_xor}),
    .data3({block10_data3_hi, block7_z}),
    .data4(block10_data4),
    .data5({block10_data5_hi, block3_out_always_comb}),
    .out(block10_out)
  );

  ref_block11 u11 (
    .a(block10_out[0]),
    .b(block5_walk_right),
    .c(block11_c),
    .d(block11_d),
    .out(block11_out),
    .out_n(block11_out_n)
  );

endmodule
