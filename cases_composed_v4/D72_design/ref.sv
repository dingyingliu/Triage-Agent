
module ref_block1 (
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



module ref_block2 (
  input [1023:0] in,
  input [7:0] sel,
  output [3:0] out
);

  assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+1], in[sel*4+0]};

endmodule



module ref_block3 (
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



module ref_block4 (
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



module ref_block5 (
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



module ref_block6 (
  input a,
  input b,
  input c,
  input d,
  output q
);

  assign q = ~a^b^c^d;

endmodule



module ref_block7 (
  input clk,
  input x,
  output z
);

  reg [2:0] s = 0;

  always @(posedge clk) begin
    s <= { s[2] ^ x, ~s[1] & x, ~s[0] | x };
  end

  assign z = ~|s;

endmodule


module RefModule (
  input clk,
  input reset,
  input block1_p1a,
  input block1_p1b,
  input block1_p1c,
  input block1_p1d,
  input block1_p1e,
  input block1_p1f,
  input block1_p2a,
  input block1_p2b,
  input block1_p2c,
  input block1_p2d,
  input [1022:0] block2_in_hi,
  input [6:0] block2_sel_hi,
  input [6:0] block4_d_hi,
  input block6_d,
  output block3_out_nand,
  output block3_out_xnor,
  output block5_out_always_comb,
  output block5_out_always_ff,
  output block6_q,
  output block7_z
);

  wire block1_p1y;
  wire block1_p2y;
  wire [3:0] block2_out;
  wire block3_out_and;
  wire block3_out_or;
  wire block3_out_xor;
  wire block3_out_nor;
  wire block3_out_anotb;
  wire [7:0] block4_q;
  wire block5_out_assign;

  ref_block1 u1 (
    .p1a(block1_p1a),
    .p1b(block1_p1b),
    .p1c(block1_p1c),
    .p1d(block1_p1d),
    .p1e(block1_p1e),
    .p1f(block1_p1f),
    .p2a(block1_p2a),
    .p2b(block1_p2b),
    .p2c(block1_p2c),
    .p2d(block1_p2d),
    .p1y(block1_p1y),
    .p2y(block1_p2y)
  );

  ref_block2 u2 (
    .in({block2_in_hi, block1_p1y}),
    .sel({block2_sel_hi, block1_p2y}),
    .out(block2_out)
  );

  ref_block3 u3 (
    .a(block2_out[0]),
    .b(block1_p1y),
    .out_and(block3_out_and),
    .out_or(block3_out_or),
    .out_xor(block3_out_xor),
    .out_nand(block3_out_nand),
    .out_nor(block3_out_nor),
    .out_xnor(block3_out_xnor),
    .out_anotb(block3_out_anotb)
  );

  ref_block4 u4 (
    .clk(clk),
    .areset(reset),
    .d({block4_d_hi, block3_out_or}),
    .q(block4_q)
  );

  ref_block5 u5 (
    .clk(clk),
    .a(block3_out_anotb),
    .b(block3_out_and),
    .out_assign(block5_out_assign),
    .out_always_comb(block5_out_always_comb),
    .out_always_ff(block5_out_always_ff)
  );

  ref_block6 u6 (
    .a(block3_out_xor),
    .b(block5_out_assign),
    .c(block3_out_nor),
    .d(block6_d),
    .q(block6_q)
  );

  ref_block7 u7 (
    .clk(clk),
    .x(block4_q[0]),
    .z(block7_z)
  );

endmodule
