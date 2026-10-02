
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



module ref_block3 (
  input [254:0] in,
  output reg [7:0] out
);

  always_comb  begin
    out = 0;
    for (int i=0;i<255;i++)
      out = out + in[i];
  end

endmodule



module ref_block4 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block5 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule



module ref_block6 (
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



module ref_block7 (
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
  input block2_bump_right,
  input block2_ground,
  input [253:0] block3_in_hi,
  input [2:0] block5_in_hi,
  input [6:0] block7_code_hi,
  output block6_out_n,
  output [3:0] block7_out,
  output block7_valid
);

  wire [15:0] block1_out;
  wire block2_walk_left;
  wire block2_walk_right;
  wire block2_aaah;
  wire [7:0] block3_out;
  wire block4_z;
  wire block5_out_and;
  wire block5_out_or;
  wire block5_out_xor;
  wire block6_out;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .e(block1_c),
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
    .bump_right(block2_bump_right),
    .ground(block2_ground),
    .walk_left(block2_walk_left),
    .walk_right(block2_walk_right),
    .aaah(block2_aaah)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_aaah}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .x(block3_out[0]),
    .y(block2_walk_right),
    .z(block4_z)
  );

  ref_block5 u5 (
    .in({block5_in_hi, block2_walk_left}),
    .out_and(block5_out_and),
    .out_or(block5_out_or),
    .out_xor(block5_out_xor)
  );

  ref_block6 u6 (
    .a(block5_out_or),
    .b(block5_out_xor),
    .c(block4_z),
    .d(block5_out_and),
    .out(block6_out),
    .out_n(block6_out_n)
  );

  ref_block7 u7 (
    .code({block7_code_hi, block6_out}),
    .out(block7_out),
    .valid(block7_valid)
  );

endmodule
