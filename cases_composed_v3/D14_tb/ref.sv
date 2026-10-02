module ref_block1 (
  input clk,
  input areset,
  input bump_left,
  input bump_right,
  output walk_left,
  output walk_right
);

  reg facing_right;

  wire flip = facing_right ? bump_right : bump_left;

  always @(posedge clk or posedge areset) begin
    if (areset)
      facing_right <= 1'b0;
    else
      facing_right <= facing_right ^ flip;
  end

  assign walk_right = facing_right;
  assign walk_left = ~facing_right;

endmodule

module ref_block2 (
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

module ref_block3 (
  input clk,
  input in,
  input areset,
  output out
);

  reg [1:0] cur;
  wire [1:0] nxt;

  assign nxt = {cur, in} == 3'b000 ? 2'd0 :
               {cur, in} == 3'b001 ? 2'd1 :
               {cur, in} == 3'b010 ? 2'd2 :
               {cur, in} == 3'b011 ? 2'd1 :
               {cur, in} == 3'b100 ? 2'd0 :
               {cur, in} == 3'b101 ? 2'd3 :
               {cur, in} == 3'b110 ? 2'd2 :
                                     2'd1;

  always @(posedge clk or posedge areset) begin
    if (areset)
      cur <= 2'd0;
    else
      cur <= nxt;
  end

  assign out = &cur;

endmodule

module ref_block4 (
  input a,
  input b,
  input c,
  output out
);

  wire [2:0] packed_in = {a, b, c};
  reg res;

  always @* begin
    case (packed_in)
      3'b000: res = 1'b0;
      default: res = 1'b1;
    endcase
  end

  assign out = res;

endmodule

module ref_block5 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = ~(~a | ~b);

  always @(*) begin
    case ({a, b})
      2'b11: out_alwaysblock = 1'b1;
      default: out_alwaysblock = 1'b0;
    endcase
  end

endmodule

module ref_block6 (
  input clk,
  input a,
  input b,
  output q,
  output state
);

  reg mem;
  wire nxt;

  assign nxt = (a & b) | (mem & (a | b));

  always @(posedge clk) begin
    mem <= nxt;
  end

  assign q = a ^ b ^ mem;
  assign state = mem;

endmodule

module ref_block7 (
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

module ref_block8 (
  input a,
  input b,
  input c,
  input d,
  output out,
  output out_n
);

  wire [1:0] pair_hit = {c & d, a & b};

  assign out = |pair_hit;
  assign out_n = ~(|pair_hit);

endmodule

module ref_block9 (
  input [7:0] code,
  output [3:0] out,
  output valid
);

  reg [4:0] res;

  assign {valid, out} = res;

  always @(*) begin
    case (code)
      8'h45:   res = 5'b1_0000;
      8'h16:   res = 5'b1_0001;
      8'h1e:   res = 5'b1_0010;
      8'h26:   res = 5'b1_0011;
      8'h2e:   res = 5'b1_0101;
      8'h36:   res = 5'b1_0110;
      8'h3d:   res = 5'b1_0111;
      8'h3e:   res = 5'b1_1000;
      8'h46:   res = 5'b1_1001;
      default: res = 5'b0_0000;
    endcase
  end

endmodule

module ref_block10 (
  input [7:0] a,
  input [7:0] b,
  output [7:0] s,
  output overflow
);

  wire [7:0] total;
  wire carry_unused;
  assign {carry_unused, total} = {1'b0, a} + {1'b0, b};
  assign s = total;
  assign overflow = (a[7] & b[7] & ~total[7]) | (~a[7] & ~b[7] & total[7]);

endmodule

module ref_block11 (
  input clk,
  input j,
  input k,
  output reg Q
);

  always @(posedge clk) begin
    case ({j, k})
      2'b00: Q <= Q;
      2'b01: Q <= 1'b0;
      2'b10: Q <= 1'b1;
      2'b11: Q <= ~Q;
    endcase
  end

endmodule

module ref_block12 (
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
