
module ref_block1 (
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



module ref_block2 (
  input a,
  input b,
  output out_assign,
  output reg out_alwaysblock
);

  assign out_assign = a & b;
  always @(*) out_alwaysblock = a & b;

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



module ref_block5 (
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

  assign p1y = &{p1a, p1b, p1c} | &{p1d, p1e, p1f};
  assign p2y = &{p2a, p2b} | &{p2c, p2d};

endmodule



module ref_block6 (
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



module ref_block7 (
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



module ref_block8 (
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



module ref_block9 (
  input [31:0] in,
  output [31:0] out
);

  assign out = {in[7:0], in[15:8], in[23:16], in[31:24]};

endmodule


module RefModule (
  input clk,
  input reset,
  input [7:0] block1_in,
  input block3_load,
  input [510:0] block3_data_hi,
  input [1:0] block4_b_hi,
  input block5_p1b,
  input block5_p1c,
  input block5_p2a,
  input block5_p2b,
  input block7_bump_left,
  input block8_b,
  input [30:0] block9_in_hi,
  output block6_out,
  output block7_walk_left,
  output block8_out_and,
  output block8_out_or,
  output block8_out_nand,
  output block8_out_nor,
  output block8_out_xnor,
  output block8_out_anotb,
  output [31:0] block9_out
);

  wire [2:0] block1_pos;
  wire block2_out_assign;
  wire block2_out_alwaysblock;
  wire [511:0] block3_q;
  wire [2:0] block4_out_or_bitwise;
  wire block4_out_or_logical;
  wire [5:0] block4_out_not;
  wire block5_p1y;
  wire block5_p2y;
  wire block7_walk_right;
  wire block8_out_xor;

  ref_block1 u1 (
    .in(block1_in),
    .pos(block1_pos)
  );

  ref_block2 u2 (
    .a(block1_pos[0]),
    .b(block1_pos[0]),
    .out_assign(block2_out_assign),
    .out_alwaysblock(block2_out_alwaysblock)
  );

  ref_block3 u3 (
    .clk(clk),
    .load(block3_load),
    .data({block3_data_hi, block2_out_assign}),
    .q(block3_q)
  );

  ref_block4 u4 (
    .a(block3_q[2:0]),
    .b({block4_b_hi, block2_out_alwaysblock}),
    .out_or_bitwise(block4_out_or_bitwise),
    .out_or_logical(block4_out_or_logical),
    .out_not(block4_out_not)
  );

  ref_block5 u5 (
    .p1a(block4_out_not[0]),
    .p1b(block5_p1b),
    .p1c(block5_p1c),
    .p1d(block4_out_or_bitwise[0]),
    .p1e(block4_out_or_logical),
    .p1f(block2_out_alwaysblock),
    .p2a(block5_p2a),
    .p2b(block5_p2b),
    .p2c(block2_out_alwaysblock),
    .p2d(block4_out_or_logical),
    .p1y(block5_p1y),
    .p2y(block5_p2y)
  );

  ref_block6 u6 (
    .clk(clk),
    .reset(reset),
    .in(block5_p1y),
    .out(block6_out)
  );

  ref_block7 u7 (
    .clk(clk),
    .areset(reset),
    .bump_left(block7_bump_left),
    .bump_right(block5_p2y),
    .walk_left(block7_walk_left),
    .walk_right(block7_walk_right)
  );

  ref_block8 u8 (
    .a(block7_walk_right),
    .b(block8_b),
    .out_and(block8_out_and),
    .out_or(block8_out_or),
    .out_xor(block8_out_xor),
    .out_nand(block8_out_nand),
    .out_nor(block8_out_nor),
    .out_xnor(block8_out_xnor),
    .out_anotb(block8_out_anotb)
  );

  ref_block9 u9 (
    .in({block9_in_hi, block8_out_xor}),
    .out(block9_out)
  );

endmodule
