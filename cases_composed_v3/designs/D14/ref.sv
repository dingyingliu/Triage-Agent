
module ref_block1 (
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



module ref_block2 (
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



module ref_block3 (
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



module ref_block4 (
  input a,
  input b,
  input c,
  output out
);

  assign out = (a | b | c);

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



module ref_block10 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [8:0] sum = a+b;
  assign s = sum[7:0];
  assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);

endmodule



module ref_block11 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk)
    Q <= j&~Q | ~k&Q;

endmodule



module ref_block12 (
  input [3:0] in,
  output out_and,
  output out_or,
  output out_xor
);

  assign out_and = &in;
  assign out_or = |in;
  assign out_xor = ^in;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_bump_left,
  input block1_bump_right,
  input [6:0] block2_d_hi,
  input block4_a,
  input block4_c,
  input block5_a,
  input [1:0] block7_a_hi,
  input block8_b,
  input [6:0] block9_code_hi,
  input [3:0] block10_a_hi,
  input [7:0] block10_b,
  input [2:0] block12_in_hi,
  output block9_valid,
  output block11_Q,
  output block12_out_and,
  output block12_out_or,
  output block12_out_xor
);

  wire block1_walk_left;
  wire block1_walk_right;
  wire [7:0] block2_q;
  wire block3_out;
  wire block4_out;
  wire block5_out_assign;
  wire block5_out_alwaysblock;
  wire block6_q;
  wire block6_state;
  wire [15:0] block7_q;
  wire block8_out;
  wire block8_out_n;
  wire [3:0] block9_out;
  wire [7:0] block10_s;
  wire block10_overflow;

  ref_block1 u1 (
    .clk(clk),
    .areset(reset),
    .bump_left(block1_bump_left),
    .bump_right(block1_bump_right),
    .walk_left(block1_walk_left),
    .walk_right(block1_walk_right)
  );

  ref_block2 u2 (
    .clk(clk),
    .reset(reset),
    .d({block2_d_hi, block1_walk_right}),
    .q(block2_q)
  );

  ref_block3 u3 (
    .clk(clk),
    .areset(reset),
    .in(block1_walk_left),
    .out(block3_out)
  );

  ref_block4 u4 (
    .a(block4_a),
    .b(block3_out),
    .c(block4_c),
    .out(block4_out)
  );

  ref_block5 u5 (
    .a(block5_a),
    .b(block2_q[0]),
    .out_assign(block5_out_assign),
    .out_alwaysblock(block5_out_alwaysblock)
  );

  ref_block6 u6 (
    .clk(clk),
    .a(block5_out_assign),
    .b(block4_out),
    .q(block6_q),
    .state(block6_state)
  );

  ref_block7 u7 (
    .a({block7_a_hi, block5_out_alwaysblock}),
    .q(block7_q)
  );

  ref_block8 u8 (
    .a(block6_q),
    .b(block8_b),
    .c(block6_state),
    .d(block7_q[0]),
    .out(block8_out),
    .out_n(block8_out_n)
  );

  ref_block9 u9 (
    .code({block9_code_hi, block8_out}),
    .out(block9_out),
    .valid(block9_valid)
  );

  ref_block10 u10 (
    .a({block10_a_hi, block9_out}),
    .b(block10_b),
    .s(block10_s),
    .overflow(block10_overflow)
  );

  ref_block11 u11 (
    .clk(clk),
    .j(block8_out_n),
    .k(block10_s[0]),
    .Q(block11_Q)
  );

  ref_block12 u12 (
    .in({block12_in_hi, block10_overflow}),
    .out_and(block12_out_and),
    .out_or(block12_out_or),
    .out_xor(block12_out_xor)
  );

endmodule
