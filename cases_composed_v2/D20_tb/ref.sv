
module ref_block1 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = (a|b) & (c|d);

endmodule



module ref_block2 (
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



module ref_block3 (
  input [7:0] in,
  output [7:0] out
);

  assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in;

endmodule



module ref_block4 (
  input [1:0] A,
  input [1:0] B,
  output z
);

  assign z = A[1:0]==B[1:0];

endmodule



module ref_block5 (
  input x,
  input y,
  output z
);

  assign z = (x^y) & x;

endmodule



module ref_block6 (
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
  input [99:0] in,
  output reg [99:0] out
);

  always_comb
    for (int i=0;i<$bits(out);i++)
      out[i] = in[$bits(out)-i-1];

endmodule



module ref_block9 (
  input a,
  input b,
  input c,
  input d,
  input e,
  output [24:0] out
);

  assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}};

endmodule



module ref_block10 (
  input [3:0] x,
  output logic f
);

  always_comb begin
    case (x)
      4'h0: f = 1;
      4'h1: f = 1;
      4'h2: f = 0;
      4'h3: f = 0;
      4'h4: f = 1;
      4'h5: f = 1;
      4'h6: f = 1;
      4'h7: f = 0;
      4'h8: f = 0;
      4'h9: f = 0;
      4'ha: f = 0;
      4'hb: f = 0;
      4'hc: f = 1;
      4'hd: f = 0;
      4'he: f = 1;
      4'hf: f = 1;
    endcase
  end

endmodule



module ref_block11 (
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


module RefModule (
  input clk,
  input reset,
  input block1_a,
  input block1_b,
  input block1_c,
  input block1_d,
  input [2:0] block2_a,
  input [1:0] block2_b_hi,
  input [1:0] block3_in_hi,
  input block4_B_hi,
  input block5_x,
  input [98:0] block7_in_hi,
  input [98:0] block8_in_hi,
  input block9_a,
  input block9_e,
  input [6:0] block11_d_hi,
  output [24:0] block9_out,
  output [7:0] block11_q
);

  wire block1_q;
  wire [2:0] block2_out_or_bitwise;
  wire block2_out_or_logical;
  wire [5:0] block2_out_not;
  wire [7:0] block3_out;
  wire block4_z;
  wire block5_z;
  wire block6_walk_left;
  wire block6_walk_right;
  wire [99:0] block7_out_both;
  wire [99:0] block7_out_any;
  wire [99:0] block7_out_different;
  wire [99:0] block8_out;
  wire block10_f;

  ref_block1 u1 (
    .a(block1_a),
    .b(block1_b),
    .c(block1_c),
    .d(block1_d),
    .q(block1_q)
  );

  ref_block2 u2 (
    .a(block2_a),
    .b({block2_b_hi, block1_q}),
    .out_or_bitwise(block2_out_or_bitwise),
    .out_or_logical(block2_out_or_logical),
    .out_not(block2_out_not)
  );

  ref_block3 u3 (
    .in({block3_in_hi, block2_out_not}),
    .out(block3_out)
  );

  ref_block4 u4 (
    .A(block2_out_or_bitwise[1:0]),
    .B({block4_B_hi, block2_out_or_logical}),
    .z(block4_z)
  );

  ref_block5 u5 (
    .x(block5_x),
    .y(block3_out[0]),
    .z(block5_z)
  );

  ref_block6 u6 (
    .clk(clk),
    .areset(reset),
    .bump_left(block5_z),
    .bump_right(block4_z),
    .walk_left(block6_walk_left),
    .walk_right(block6_walk_right)
  );

  ref_block7 u7 (
    .in({block7_in_hi, block6_walk_right}),
    .out_both(block7_out_both),
    .out_any(block7_out_any),
    .out_different(block7_out_different)
  );

  ref_block8 u8 (
    .in({block8_in_hi, block6_walk_left}),
    .out(block8_out)
  );

  ref_block9 u9 (
    .a(~block9_a),
    .b(block8_out[0]),
    .c(block7_out_different[0]),
    .d(block7_out_both[0]),
    .e(block9_e),
    .out(block9_out)
  );

  ref_block10 u10 (
    .x(block7_out_any[3:0]),
    .f(block10_f)
  );

  ref_block11 u11 (
    .clk(clk),
    .areset(reset),
    .d({block11_d_hi, block10_f}),
    .q(block11_q)
  );

endmodule
